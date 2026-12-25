# brloureiro.github.io — the Folio theme

A small Jekyll site in a working-notebook style (IM Fell, EB Garamond and a
handwritten Caveat for margin notes). Everything you update regularly is a
Markdown file or a short YAML list — no HTML needed.

## Where things live

| To change…                                   | Edit                                   |
|----------------------------------------------|----------------------------------------|
| Introduction paragraph, margin notes         | `index.md`                             |
| Name, position, address, e-mail, accent colour, footer links | `_config.yml`          |
| Top menu, Projects dropdown                  | `_data/navigation.yml`                 |
| Research threads (§ i)                       | `_data/research.yml`                   |
| "Recent works" on the home page              | `_data/recent_works.yml`               |
| Group: current (§ ii); everyone (/group/)    | `_data/group.yml`                      |
| Positions: PhD, postdocs, timeline, stamp (§ iii) | `_data/positions.yml`             |
| Courses, organised events, schools (§ iv and /teaching/) | `_data/teaching.yml`       |
| Full publication list (/publications/)       | `_bibliography/papers.bib`             |
| News (/news/)                                | one file per item in `_news/`          |
| Biography, course pages                      | `_pages/*.md`                          |
| MAPLE project page                           | `_projects/maple.md`                   |
| PDFs, images                                 | `assets/pdf/`, `assets/img/`, `assets/iasd/`, `assets/iaso/` |
| Blog posts (off until you switch it on)      | `_posts/`, drafts in `_drafts/`        |
| Group wiki pages                             | the private `group-wiki` repository    |
| Restaurant cards on the wiki                 | `life-at-ens/_restaurants.md` in the `group-wiki` repository |
| Look of the wiki, its sections, its passphrase page | `_style/` in the `group-wiki` repository |
| Look and layout                              | `assets/css/main.css`, `_layouts/`, `_includes/` |

## Common tasks

**Add a paper.** Paste its BibTeX at the top of `_bibliography/papers.bib`.
Optional fields the website understands (they are hidden from the BibTeX box):

```bibtex
  abbr     = {ICML},                 % label in the left margin
  note_web = {Spotlight},            % shown after the venue
  arxiv    = {2302.08923},           % adds an arXiv link
  pdf      = {mypaper.pdf},          % a file in assets/pdf/ or a full URL
  html     = {https://…},            % publisher page
  abstract = {…},                    % adds an "Abstract" toggle
  maple    = {true},                 % also list it on the MAPLE page
```

The home page shows the first five papers of this file, so a new paper at the
top appears there by itself.

**Add news.** Create `_news/neurips2027.md`:

```markdown
---
date: 2027-09-25
---
Our paper [Title](https://arxiv.org/abs/…) was accepted at NeurIPS 2027!
```

**Someone joins or leaves the group.** In `_data/group.yml`, add them under
`postdocs:` or `phd:`. When they leave, move the entry to the top of
`former:` with `stage`, `year`, and optionally `from`, `with` (co-supervisor)
and `now` (e.g. `now: postdoc at Harvard`). Visitors go in `visiting:` while
here and in `visitors:` afterwards.

**Open or close the PhD call.** Change or empty `stamp:` in
`_data/positions.yml`, and update the margin note in `index.md`.

**New course.** Add it at the top of `courses:` in `_data/teaching.yml`
(set `current: true` and remove it from last year's course), and copy one of
the course pages in `_pages/` (e.g. `iaso.md`), changing its `permalink`.

**New project in the dropdown.** Add a child under *Projects* in
`_data/navigation.yml`. For a page hosted here, copy `_projects/maple.md`.

## Blog ("Notebook")

Switched off until `blog.enabled: true` in `_config.yml`; while off, nothing
about it is published. When on, it adds *Notebook* to the menu, a short
"From the notebook" list on the home page, `/blog/` and an Atom feed at
`/feed.xml`. Rename it with `blog.title`.

**Write a post** as `_posts/2027-01-15-short-title.md` (served at
`/blog/2027/short-title/`). Work in progress goes in `_drafts/` (no date in
the file name), which is never published. To preview drafts, first set
`blog.enabled: true` in `_config.preview.yml`, then run:

```sh
bundle exec jekyll serve --drafts --config _config.yml,_config.preview.yml
```

`_drafts/example-gradient-descent-quadratic.md` shows every feature; keep it
as a reference. In short:

```markdown
---
title: Why the flattest direction sets the pace
subtitle: One line under the title.
date: 2027-01-15
tags: [optimisation, random matrices]
---

Inline maths $\lambda_{\min}$ and $|1-\eta\lambda|$, displayed:

$$ \eta^\star = \frac{2}{\lambda_{\max}+\lambda_{\min}} $$

\begin{align}\label{eq:gd}
w_{t+1} &= w_t - \eta \nabla f(w_t)
\end{align}
and refer to \eqref{eq:gd}. Macros such as \R and \E are in _config.yml.

{% include figure.html src="/assets/blog/my-post/anim.gif" caption="What it shows." %}

A citation from papers.bib {% cite defilippis2024dimensionfree %}, a footnote.[^1]

## References
{% bibliography --cited --group_by none %}

[^1]: The footnote text.
```

- Maths: write LaTeX as in a paper; `$`, `|`, `_` and `*` inside formulas are
  safe. Write `\$` for a literal dollar sign.
- Code: fenced blocks with a language (```` ```python ````) get highlighting and
  a copy button.
- Figures: put images, GIFs or short `.mp4` videos in `assets/blog/<post>/`
  and use `figure.html` (numbered "Fig. 1., Fig. 2."); add `wide=true` to let
  a figure bleed past the text column.
- Interactive bits: raw HTML and `<script>` work inside a post.
- Each post ends with a "Cite this note" BibTeX box, the licence
  (`blog.license`) and links to the previous and next notes.

**Comments** use [giscus](https://giscus.app): comments are stored as GitHub
Discussions in this repository, so commenters need a GitHub account and you
moderate from GitHub. To turn them on: Settings › General › Features › tick
*Discussions*; create a discussion category "Blog comments" (type
*Announcement*, so only giscus can open threads); install the giscus app
(https://github.com/apps/giscus) on this repository; then enter the
repository on giscus.app and copy `data-repo-id` and `data-category-id` into
`comments.giscus` in `_config.yml`. A post can opt out with `comments: false`.

## Group wiki (members only)

GitHub Pages cannot require a login, so the wiki is protected by
**encryption with a shared passphrase**: at each build, every wiki page is
encrypted (AES-256, with [StatiCrypt](https://github.com/robinmoisson/staticrypt))
and the published HTML is unreadable without the passphrase. Members enter
it once per device ("remember me" lasts 60 days) and can then move freely
between pages. The page sources live in a separate **private** repository,
because this website repository is public.

What it protects well: group policies, practical information, anything you
would put in an internal handbook. What it does not do: per-person access
(everyone shares one passphrase; change it when people leave), or protect
images and PDFs stored in the wiki (they are not encrypted, only unlisted).
Do not put personal data or anything confidential in it.

**Setting it up (once):**

1. Create a private repository `brloureiro/group-wiki` and push the contents
   of `group-wiki-starter.zip` to it. (A different name: change `WIKI_REPO`
   in `.github/workflows/deploy.yml`.)
2. Create a read-only token for it: GitHub › Settings › Developer settings ›
   Fine-grained tokens › Generate; *Only select repositories* → `group-wiki`;
   *Repository permissions* → *Contents: Read-only*. Choose a long expiry and
   note the date.
3. In **this** repository, Settings › Secrets and variables › Actions › New
   repository secret, add:
   - `WIKI_REPO_TOKEN`: the token from step 2;
   - `WIKI_PASSWORD`: the passphrase for members. Use four or five random
     words (e.g. `quartz-ulm-ferry-lantern-oboe`); short passwords can be
     guessed offline;
   - `WIKI_SALT`: the output of `openssl rand -hex 16`.
4. Set `group_wiki.enabled: true` in `_config.yml` and push. A *Group wiki*
   link with a padlock appears in the footer; send members the address
   `https://brloureiro.github.io/wiki/` and the passphrase.

**The look** is part of the wiki, not of this website: colours, layout, sections
and the passphrase page are in the `_style` folder of the private repository.
`_plugins/group_wiki.rb` builds the wiki on its own and adds it to the website.

**Editing:** push Markdown pages to the private repository. The site rebuilds
every night; to publish at once, open this repository › Actions › *Build and
deploy* › *Run workflow*.

**Changing the passphrase** (e.g. each September): update `WIKI_PASSWORD`
and `WIKI_SALT`, then run the workflow. Everyone has to enter the new one.

**Safety checks in the build:** wiki files committed to this public
repository stop the build; a missing or malformed passphrase or salt, an
unexpected file type, or any page left unencrypted removes the wiki from
that build (the rest of the site is still published) and marks the run with
an error.

**Previewing locally:** clone the private repository into `_wiki/` in this
folder (`git clone git@github.com:brloureiro/group-wiki.git _wiki`); it is
listed in `.gitignore` so it cannot be committed here. Then run the preview
command above and open http://localhost:4000/wiki/ (unencrypted, on your
machine only).

## First-time switch-over from al-folio

The package leaves out `assets/pdf/`, `assets/iasd/` and `assets/iaso/`,
which stay as they are in the repository. From a clone of the repository:

```sh
git checkout -b folio
# remove the al-folio files, keeping .git and the three PDF folders
find . -mindepth 1 -maxdepth 1 ! -name .git ! -name assets -exec git rm -r -q {} +
find assets -mindepth 1 -maxdepth 1 ! -name pdf ! -name iasd ! -name iaso -exec git rm -r -q {} +
unzip -o ~/Downloads/brloureiro-site-folio.zip
git add -A
git commit -m "New Folio design"
git push -u origin folio
```

Then merge `folio` into `master` (a pull request on GitHub is easiest). The
merge triggers the build, and the new site is live a minute or two later.
To roll back, revert the merge commit.

## Publishing

Every push to `master` runs `.github/workflows/deploy.yml`, which builds the
site and publishes it to the `gh-pages` branch, the same mechanism as the
previous theme. GitHub Pages must serve the `gh-pages` branch
(Settings › Pages › *Deploy from a branch* › `gh-pages` / root). The
**Actions** tab shows each build; a red cross there means the site was not
updated and the log says why (usually a YAML indentation slip or an
unbalanced brace in the BibTeX).

## Previewing on your computer (optional)

With Ruby 3.x installed:

```sh
bundle install
bundle exec jekyll serve --livereload
# open http://localhost:4000

# with the blog (including drafts) and the wiki switched on:
bundle exec jekyll serve --livereload --drafts --config _config.yml,_config.preview.yml
```

## Notes on the move from al-folio

- `/jobs/` now redirects to the matching section of the home page, and
  `/projects/` redirects to MAPLE. Course pages, `/bio/`, `/group/`,
  `/publications/`, `/teaching/`, `/news/` and every file under `assets/` keep
  their addresses.
- Old addresses of single news items (`/news/item/`) redirect to `/news/`.
- Removed: al-folio's sample blog posts, sample projects and one sample
  announcement, its theme assets (Bootstrap, MathJax, fonts, JS) and the RSS
  feed.
- The MAPLE portraits are the whole scanned photos, as WebP files 480 px wide
  (they display at 140 px).
- The site needs no Sass and no ImageMagick. The build uses Node only to
  encrypt the wiki, when the wiki is on.
