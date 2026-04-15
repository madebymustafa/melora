#!/usr/bin/env bash
# Builds the browser demo: the app inside a phone frame with iPhone/Android and
# Dark/Light switches. Output: build/web — a static site for any host
# (Cloudflare Pages, GitHub Pages, Netlify, Vercel, S3...).
#
#   tool/build_web_demo.sh            # site served from the domain root
#   tool/build_web_demo.sh /audiobook/ # site served from a sub-path (e.g. GitHub Pages project site)
set -euo pipefail
cd "$(dirname "$0")/.."

BASE_HREF="${1:-/}"
flutter build web --release --dart-define=DEMO=true --base-href "$BASE_HREF"

# Long cache for fingerprinted engine files; always revalidate the app shell.
cat > build/web/_headers <<'HEADERS'
/canvaskit/*
  Cache-Control: public, max-age=31536000, immutable
/assets/*
  Cache-Control: public, max-age=86400
/*
  Cache-Control: public, max-age=0, must-revalidate
HEADERS

# GitHub Pages: skip Jekyll processing so folders starting with "_" are served.
touch build/web/.nojekyll

echo "Web demo ready in build/web ($(du -sh build/web | cut -f1))."
