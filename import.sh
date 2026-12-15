#!/usr/bin/env bash
# One-shot importer for the FORR website.
# Downloads the site archive, puts all files in the repo, turns on GitHub
# Pages, then deletes itself. If it fails, it opens an issue saying why.
set -uo pipefail

REPO=$(git remote get-url origin | sed 's#.*github.com[:/]##; s#\.git$##')
LOG=/tmp/import_err.log
: > "$LOG"

fail() {
  msg="$1"
  echo "IMPORT FAILED: $msg" | tee -a "$LOG"
  jq -n --arg b "$msg" '{title:"Website import failed", body:("The import run failed:\n\n```\n" + $b + "\n```\n\nReply in the chat and the download link will be refreshed - the workflow then retries automatically.")}' > /tmp/issue.json 2>/dev/null || true
  curl -sS -X POST -H "Authorization: Bearer $T" -H "Accept: application/vnd.github+json" \
    "https://api.github.com/repos/$REPO/issues" -d @/tmp/issue.json >/dev/null 2>&1 || true
  exit 1
}

want=$(sed -n 's/^md5=//p' import-urls.txt)
[ -n "$want" ] || fail "no md5= line found in import-urls.txt"
echo "Expecting MD5: $want"

ok=0
while read -r url; do
  [ -z "$url" ] && continue
  echo "Trying direct download: $url"
  rm -f /tmp/site.zip
  if curl -fsSL --connect-timeout 20 --retry 2 --retry-all-errors -o /tmp/site.zip "$url" 2>>"$LOG"; then
    got=$(md5sum /tmp/site.zip | cut -d' ' -f1)
    if [ "$got" = "$want" ]; then ok=1; break; fi
    echo "MD5 mismatch: $got"
  else
    echo "download failed: $url" | tee -a "$LOG"
  fi
done < <(grep -v '^md5=' import-urls.txt)

if [ "$ok" != 1 ]; then
  while read -r u; do
    case "$u" in */dl/*|'') continue;; esac
    echo "Scraping landing page: $u"
    real=$(curl -fsSL --connect-timeout 20 "$u" 2>>"$LOG" | grep -oE 'https://tmpfiles\.org/dl/[^"]+' | head -n1 || true)
    [ -z "$real" ] && continue
    echo "Found fresh link: $real"
    curl -fsSL --connect-timeout 20 -o /tmp/site.zip "$real" 2>>"$LOG" || continue
    [ "$(md5sum /tmp/site.zip | cut -d' ' -f1)" = "$want" ] && { ok=1; break; }
  done < <(grep -v '^md5=' import-urls.txt)
fi

[ "$ok" = 1 ] || fail "Could not download the site archive - the tmpfiles.org link probably expired (they last 60 minutes). Ask for a fresh link; updating import-urls.txt retriggers this automatically."

rm -rf /tmp/site && mkdir -p /tmp/site
unzip -q /tmp/site.zip -d /tmp/site || fail "could not unzip the archive"
find /tmp/site -name '.DS_Store' -delete
find /tmp/site -name '__MACOSX' -type d -exec rm -rf {} + 2>/dev/null || true

git config user.name 'github-actions[bot]'
git config user.email '41898282+github-actions[bot]@users.noreply.github.com'
cp -a /tmp/site/. .
git rm -q --ignore-unmatch import-urls.txt import.sh .github/workflows/import-site.yml
git add -A
if git diff --cached --quiet; then
  echo "Nothing new to commit"
else
  git commit -m 'Import FORR website (85 files)'
  git push 2>>"$LOG" || fail "git push failed"
  echo "IMPORT_OK"
fi

branch=$(git rev-parse --abbrev-ref HEAD)
code=$(curl -sS -o /tmp/pages.json -w '%{http_code}' -X POST \
  -H "Authorization: Bearer $T" -H 'Accept: application/vnd.github+json' \
  "https://api.github.com/repos/$REPO/pages" \
  -d "{\"source\":{\"branch\":\"$branch\",\"path\":\"/\"}}" 2>>"$LOG") || code=000
echo "Pages enable HTTP $code"
if [ "$code" != 201 ] && [ "$code" != 409 ]; then
  fail "enabling GitHub Pages failed (HTTP $code): $(head -c 400 /tmp/pages.json)"
fi

for i in $(seq 1 20); do
  sleep 15
  c=$(curl -sS -o /dev/null -w '%{http_code}' 'https://teodoucet29-ux.github.io/FORR/' || true)
  echo "attempt $i: HTTP $c"
  [ "$c" = 200 ] && { echo 'SITE_IS_LIVE'; exit 0; }
done
echo 'Pages is still building - it will be live within a few minutes'
