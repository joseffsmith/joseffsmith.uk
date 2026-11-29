# joseffsmith.uk

The homepage at https://joseffsmith.uk: a list of the sites running on the domain. It's one static
page in `site/`, with no build step.

## Deploying

Push to `main`. [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml) sends `site/` to the
Hetzner box as a tarball, then checks that the live page matches the commit.

- The workflow logs in with its own SSH key (`HOME_DEPLOY_KEY` secret). On the server, that key's
  line in `/root/.ssh/authorized_keys` has a forced command, `/root/home-deploy.sh`
  ([`server/home-deploy.sh`](server/home-deploy.sh)), so the key can only replace the homepage files.
- `HETZNER_KNOWN_HOSTS` (a repo variable) pins the server's SSH host key.
- `./deploy.sh` does the same from a Mac that has the `hetzner` SSH login.

## On the server

- Files: `/var/www/home`.
- nginx: the `joseffsmith.uk` server in `/etc/nginx/sites-available/default` serves `location /`
  from there. Its other paths (`/golf`, `/contract-whist`, `/spotify-quiz`, `/api`, the iOS
  `.well-known` files) belong to other apps and are left alone.
- [`server/nginx-homepage.sh`](server/nginx-homepage.sh) is the one-off change that pointed `/` here
  on 2026-11-29. Before that, `/` proxied to port 8001, where nothing ran, and fell back to a
  "Nothing here yet" page. The original file is backed up in `/root/nginx-backup-20261129-homepage/`.

The design came from a canvas of four directions; this is direction A.
