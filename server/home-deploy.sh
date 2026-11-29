#!/usr/bin/env bash
# Installed on Hetzner as /root/home-deploy.sh. It's the forced command for the homepage deploy key
# in /root/.ssh/authorized_keys, so that key can do this and nothing else.
#
# Reads a gzipped tarball of site/ on stdin and swaps it into /var/www/home, where nginx serves
# https://joseffsmith.uk/. Any command the client asks for is ignored.
set -euo pipefail
umask 022

dest=/var/www/home
max_bytes=20000000

work=$(mktemp -d /var/tmp/home-deploy.XXXXXX)
trap 'rm -rf "$work"' EXIT

head -c $((max_bytes + 1)) > "$work/site.tgz"
if [ "$(stat -c %s "$work/site.tgz")" -gt "$max_bytes" ]; then
  echo "home-deploy: upload is over $max_bytes bytes, refusing" >&2
  exit 1
fi

mkdir "$work/site"
tar -xzf "$work/site.tgz" -C "$work/site" --no-same-owner --no-same-permissions

# Only plain files and folders: no links, devices or anything else.
if [ -n "$(find "$work/site" ! -type f ! -type d -print -quit)" ]; then
  echo "home-deploy: the upload has something other than files and folders, refusing" >&2
  exit 1
fi
if [ ! -f "$work/site/index.html" ]; then
  echo "home-deploy: no index.html in the upload, refusing" >&2
  exit 1
fi

chmod -R u=rwX,go=rX "$work/site"
new="$dest.new"
rm -rf "$new" "$dest.old"
mv "$work/site" "$new"
if [ -d "$dest" ]; then mv "$dest" "$dest.old"; fi
mv "$new" "$dest"
rm -rf "$dest.old"
echo "home-deploy: deployed $(find "$dest" -type f | wc -l) files to $dest"
