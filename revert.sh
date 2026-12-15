#!/usr/bin/env bash
# Restores all site files to the exact state right after the original import
# (commit 31836c9), undoing the website-feedback-tool changes.
set -euo pipefail

BASE=31836c97434c51008e0f3f75475ae791785fbd3c

git config user.name 'github-actions[bot]'
git config user.email '41898282+github-actions[bot]@users.noreply.github.com'

git checkout "$BASE" -- \
  404.html index.html maps.html \
  FORR/about.html FORR/contacts.html FORR/donate.html FORR/membership.html FORR/news.html FORR/resources.html \
  RRRS/contacts.html RRRS/index.html RRRS/know.html RRRS/news.html RRRS/photos.html RRRS/plan.html RRRS/shelters.html RRRS/sponsors.html \
  assets/styles/forr.css assets/styles/home.css assets/styles/resources.css assets/styles/rrrs.css

git rm -q -f --ignore-unmatch \
  assets/images/banner-mobile-cabin.jpg \
  assets/images/forr-logo-square.png \
  .gitignore

if git diff --cached --quiet; then
  echo 'Site already matches the original import - nothing to revert'
  exit 0
fi

git commit -m 'Revert feedback-tool changes (restore original imported site)'
git push
echo REVERT_OK
