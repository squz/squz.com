#!/usr/bin/env bash
# Static-site gate for squz.com.
#
# Two classes of defect this repo has actually shipped:
#   1. An <img src> / <a href> pointing at a path that is not in the repo, so
#      GitHub Pages serves a 404 (the homepage hero image did this for months).
#   2. A mailto: contact on the squz.com domain, which has no MX record and so
#      cannot receive mail — including on the COPPA-facing privacy policy.
#
# Both are checked here against the files as committed, so divergence between
# what a page claims and what the site can serve fails before it ships.

set -euo pipefail

cd "$(dirname "$0")/.."

CONTACT_DOMAIN="squz.com"
status=0

fail() {
  printf '✗ %s\n' "$1" >&2
  status=1
}

# --- 1. Local link and asset targets must exist in the repo -----------------

while IFS= read -r html; do
  dir="$(dirname "$html")"
  # Pull the value of every src="..." and href="..." on the page.
  while IFS= read -r target; do
    case "$target" in
      ''|http:*|https:*|mailto:*|tel:*|data:*|'#'*) continue ;;
    esac
    # Strip any query string or fragment before resolving to a path.
    target="${target%%\#*}"
    target="${target%%\?*}"
    [[ -n "$target" ]] || continue

    case "$target" in
      /*) path=".$target" ;;
      *)  path="$dir/$target" ;;
    esac
    # A directory reference is served by its index.html.
    [[ "$path" == */ ]] && path="${path}index.html"
    [[ -d "$path" ]] && path="$path/index.html"

    if [[ ! -f "$path" ]]; then
      fail "$html references '$target', which is not in the repo (would 404)"
    fi
  done < <(grep -o -E '(src|href)="[^"]*"' "$html" | sed -E 's/^(src|href)="//; s/"$//')
done < <(find . -name '.git' -prune -o -name '_archived' -prune -o -name '*.html' -print)

# --- 2. Contact addresses on our own domain need a mail server --------------

mx="$(dig MX "$CONTACT_DOMAIN" +short 2>/dev/null || true)"
if [[ -z "$mx" ]]; then
  hits="$(grep -r -l -E "mailto:[^\"]*@$CONTACT_DOMAIN" --include='*.html' . || true)"
  if [[ -n "$hits" ]]; then
    while IFS= read -r f; do
      fail "$f offers a mailto: on $CONTACT_DOMAIN, which has no MX record and cannot receive mail"
    done <<< "$hits"
  fi
fi

# --- 3. URLs promised to App Store Connect must be servable -----------------
#
# docs/app-store-urls.md records the privacy-policy and developer-website URLs
# each app's Connect entry must point at. Connect itself is outside git, so the
# most this can check is that our half of the contract still exists.

APP_STORE_URLS_DOC="docs/app-store-urls.md"
if [[ -f "$APP_STORE_URLS_DOC" ]]; then
  while IFS= read -r url; do
    path=".${url#https://squz.com}"
    [[ "$path" == */ ]] && path="${path}index.html"
    if [[ ! -f "$path" ]]; then
      fail "$APP_STORE_URLS_DOC promises App Store Connect '$url', which is not in the repo"
    fi
  done < <(grep -o -E 'https://squz\.com[^`| ]*' "$APP_STORE_URLS_DOC" | sort -u)
fi

if [[ $status -eq 0 ]]; then
  echo "✓ site check: all local links resolve; no unreachable contact addresses"
fi
exit $status
