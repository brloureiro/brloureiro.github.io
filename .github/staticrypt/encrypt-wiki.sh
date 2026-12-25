#!/usr/bin/env bash
# Encrypts every page of the built wiki (_site/wiki) with the shared
# passphrase, and makes sure nothing readable is published under /wiki/.
#
# Needs: WIKI_PASSWORD (the passphrase) and WIKI_SALT (32 hex characters,
# e.g. from `openssl rand -hex 16`). Both are repository secrets.
# If anything is missing or looks wrong, the wiki is REMOVED from the build
# (the rest of the site is still published) and the run shows an error.
#
# Usage: .github/staticrypt/encrypt-wiki.sh [site-dir]   (default: _site)

set -euo pipefail
SITE="${1:-_site}"
WIKI="$SITE/wiki"
# The page that asks for the passphrase comes with the wiki.
FORM="$(cd "$(dirname "$0")/../.." && pwd)/_wiki/_style/password.html"

drop_wiki() {
  echo "::error::$1 The wiki was left out of this build."
  rm -rf "$WIKI"
  exit 0
}

if [ ! -d "$WIKI" ]; then
  echo "No wiki in this build (the private repository was not fetched)."
  exit 0
fi

[ -n "${WIKI_PASSWORD:-}" ] || drop_wiki "The WIKI_PASSWORD secret is not set."
[[ "${WIKI_SALT:-}" =~ ^[0-9a-f]{32}$ ]] || drop_wiki "The WIKI_SALT secret must be 32 lowercase hexadecimal characters."

[ -f "$FORM" ] || drop_wiki "The passphrase page _style/password.html is missing from the wiki."

# Only pages and plain images/PDFs may live under /wiki/; pages get encrypted,
# images and PDFs do not (they are reachable only by their exact address).
unexpected="$(find "$WIKI" -type f ! \( -iname '*.html' -o -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \
  -o -iname '*.gif' -o -iname '*.svg' -o -iname '*.webp' -o -iname '*.pdf' \) -print)"
[ -z "$unexpected" ] || drop_wiki "Unexpected files under /wiki/ (they would be readable by anyone): $unexpected"

# Run from inside the site folder so pages are replaced in place (wiki/… → wiki/…).
cd "$SITE"
STATICRYPT_PASSWORD="$WIKI_PASSWORD" npx --yes staticrypt@3.5.4 wiki -r -d . \
  --config false --salt "$WIKI_SALT" --remember 60 --short \
  -t "$FORM" \
  --template-title "Group wiki" \
  --template-instructions "These pages are for members of the group. Enter the passphrase you were given; tick the box to stay unlocked on this device." \
  --template-placeholder "Passphrase" \
  --template-button "Open" \
  --template-remember "Remember me on this device for 60 days" \
  --template-error "That passphrase is not right." \
  --template-color-primary "#9a3a22" \
  --template-color-secondary "#ffffff" > /dev/null

cd - > /dev/null

# Every page must now be the encrypted version, and nothing may have been
# written outside the original pages.
[ ! -e "$WIKI/wiki" ] || drop_wiki "Encryption wrote to an unexpected place."
plain="$(find "$WIKI" -iname '*.html' -exec grep -L 'staticrypt-form' {} + || true)"
[ -z "$plain" ] || drop_wiki "Some wiki pages were not encrypted: $plain"

echo "Encrypted $(find "$WIKI" -iname '*.html' | wc -l | tr -d ' ') wiki pages."
