# User documentation

## Start the website

From the project root, ensure `.env` exists and has unique passwords in place
of all placeholders. Start the services with:

```sh
make
```

If the shell reports `make: command not found`, install GNU Make with
`sudo apt update` and `sudo apt install make`.

Your account needs access to the Docker socket to run these commands without
`sudo`. Membership in the `docker` group provides access but effectively
grants root-level control of the VM.

Visit `https://<login>.42.fr`, using the domain configured in `.env`. NGINX
uses a self-signed certificate for this local project, so a browser will show
a certificate warning. Do not use this certificate setup as-is for a public
website.

The WordPress administrator account is configured by `WP_ADMIN_USER` and
`WP_ADMIN_PASSWORD` in the private `.env` file. The additional author account
is configured by `WP_USER` and `WP_USER_PASSWORD`. Never share or commit those
credentials. These WordPress account passwords are applied only when the
accounts are first created; change an existing account's password in the
WordPress dashboard.

## Service controls

```sh
make status   # Show service state
make logs     # Follow service logs
make down     # Stop and remove containers and network; keep site data
make up       # Start the services again
make re       # Recreate the running stack
make fclean   # Permanently erase project images and data; asks first
```

The database and WordPress files are stored under `$HOME/data` (that is,
`/home/<login>/data`). They remain there when the containers stop or are
rebuilt. Back up these directories before making system-level changes.

## Troubleshooting

- If the site does not resolve, check that the domain in `.env` maps to the
  VM's local IP in the VM's hosts file.
- If a service fails to start, inspect `make status` and `make logs`.
- Do not change database credentials in `.env` after initialization without
  coordinating the MariaDB account and WordPress's `wp-config.php`. Changing
  `.env` alone is not a safe database credential migration.
- Only NGINX is published to the host, on port 443.
