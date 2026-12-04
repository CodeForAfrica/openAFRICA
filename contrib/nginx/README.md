# nginx config for the openAFRICA dokku host

Host-level nginx files for `open.africa` (dokku app `ckan`). The folder names show where each file goes:

| File in this repo | Installed at |
| --- | --- |
| `etc-nginx-conf.d/01-cfa-global-limit.conf` | `/etc/nginx/conf.d/01-cfa-global-limit.conf` (http level: `map` and `limit_req_zone`) |
| `dokku-ckan-nginx.conf.d/cfa-global-limit.conf` | `/home/dokku/ckan/nginx.conf.d/cfa-global-limit.conf` (server level: `limit_req`) |

## Global page-request cap

- Limits page requests from **all clients combined** to 600 per minute (10/s), with a burst of 100.
- Exempt: `/api/`, `/webassets/`, `/base/`, `/favicon.ico` and `/robots.txt`.
- Rejected requests get a 429. The status comes from `limit_req_status 429` in the existing `cfa-bot-limiter.conf` on the host, which is not in this repo yet.

## Install / update

On the host, as root, from a checkout of this repo:

```sh
sudo contrib/nginx/install-global-limit.sh
```

The script:

1. Backs up the current files to `/root/nginx-backup-<UTC timestamp>/`.
2. Installs the new files.
3. Runs `nginx -t`, then reloads nginx.
4. If `nginx -t` fails, restores the previous files and does not reload.

If the installed files already match the repo, it does nothing.

## Rollback

```sh
sudo rm /etc/nginx/conf.d/01-cfa-global-limit.conf /home/dokku/ckan/nginx.conf.d/cfa-global-limit.conf
sudo nginx -t && sudo systemctl reload nginx
```
