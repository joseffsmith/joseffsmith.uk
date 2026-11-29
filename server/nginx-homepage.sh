#!/usr/bin/env bash
# One-off, 2026-11-29: point joseffsmith.uk's `location /` at /var/www/home (this homepage)
# instead of the proxy to 127.0.0.1:8001 (nothing runs there) with the placeholder fallback.
# The other locations (/golf, /contract-whist, /spotify-quiz, /api, the iOS link files) stay as they are.
# Run from the Mac: ssh hetzner 'bash -s' < nginx-homepage.sh
set -euo pipefail
f=/etc/nginx/sites-available/default
b=/root/nginx-backup-20261129-homepage
mkdir -p "$b"
cp -p "$f" "$b/default"
echo "Backed up $f to $b/default"

python3 - "$f" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
old = """      location / {
          proxy_pass http://127.0.0.1:8001;
          # Placeholder while nothing runs on 8001 (2026-11-29, from the homelab repo: hetzner/placeholder).
          error_page 502 503 504 = @placeholder;
          proxy_set_header Host $host;
          proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
      }

      location @placeholder {
          root /var/www/placeholder;
          try_files /index.html =404;
      }
"""
new = """      # Homepage (2026-11-29): static files from ~/Code/joseffsmith.uk on Joe's Mac, copied here by its deploy.sh.
      # Was: proxy to 127.0.0.1:8001 (nothing ran there) with the homelab's placeholder page as the fallback.
      location / {
          root /var/www/home;
          try_files $uri $uri/ =404;
      }
"""
n = s.count(old)
if n != 1:
    sys.exit(f"Expected the old 'location /' block exactly once, found {n}. Nothing changed.")
open(p, "w").write(s.replace(old, new))
print("Rewrote 'location /' in", p)
PY

if nginx -t; then
  systemctl reload nginx
  echo "nginx reloaded"
else
  cp -p "$b/default" "$f"
  echo "nginx -t failed: put the backup back, nothing reloaded" >&2
  exit 1
fi
