source "https://rubygems.org"

gem "jekyll", "~> 4.3"

group :jekyll_plugins do
  gem "jekyll-scholar", "~> 7.2"   # builds /publications/ from _bibliography/papers.bib
end

# Needed for `bundle exec jekyll serve` on Ruby 3+
gem "webrick", "~> 1.8"
# No longer bundled with Ruby 3.4+; required by the bibliography tools
gem "csv"
gem "bigdecimal"
gem "logger"
