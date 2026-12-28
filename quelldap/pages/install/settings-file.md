# Settings file (`.env`)

Every setting the server reads from its `.env` file. Most day-to-day settings are on the
[Settings page](../admin/settings.md) instead, and what is saved there overrides this file.

```ini
# Every setting QuellDAP reads, for reference. backend/.env.example is the short list to copy.
# Settings the Admin UI manages (Settings page: logging, updates, LDAP listener and its
# certificate, read-only API keys, time zone, scheduler, CORS, public address, redirect,
# HSTS, trusted proxies, client certificates) are stored in the database. Their lines here
# are first-run defaults only, and are commented out.

# QuellDAP settings. Copy to backend/.env and fill in. Never commit the real file.
#
# Directory sources (the AD server, OU paths, service account and its password) are
# not set here. Add them on the Sources page of the Admin UI. Without an enabled source,
# QuellDAP runs on local users and groups only.

# --- Development -----------------------------------------------------------

# Development only: allow a source with SSL/TLS or certificate checking turned off.
# Passwords then cross the network in a form that can be read or intercepted.
# QUELLDAP_ALLOW_INSECURE_LDAP=false

# --- API --------------------------------------------------------------------

# Admin key: full access to the Admin UI, sync, settings and custom groups. Anyone holding
# it has full access. On the first run, when this file is missing, QuellDAP generates one and
# shows it once in the console. You can also set your own here, or replace it later and restart.
# Generate one (Python, any platform):
#   python -c "import secrets; print(secrets.token_urlsafe(32))"
# QUELLDAP_ADMIN_API_KEY=
# Shared with the UI server (split install). Generated on the first run; copy it into ui.env.
# QUELLDAP_UI_SERVER_KEY=


# --- Settings on the Admin UI ----------------------------------------------
# Time zone, public address, browser origins (CORS), scheduled jobs, HTTP redirect port,
# HSTS, reverse proxies, client-certificate CA and the require-certificate switch are set
# on the Settings page of the Admin UI and stored in the database. They are not read from
# this file once saved; these are only the first-run defaults. Localhost origins always
# stay allowed, so a bad value cannot lock the Admin UI out. Restart after changing the
# time zone, scheduler, CORS origins, redirect port or client CA (the page says which).
# QUELLDAP_TIMEZONE=Etc/GMT-3
# QUELLDAP_PUBLIC_URL=https://dir.example.com
# QUELLDAP_CORS_ORIGINS=http://localhost:5173
# QUELLDAP_SCHEDULER_ENABLED=true
# QUELLDAP_HTTP_REDIRECT_PORT=80
# QUELLDAP_HSTS_MAX_AGE=31536000
# QUELLDAP_TRUSTED_PROXIES=127.0.0.1
# QUELLDAP_CLIENT_CERT_HEADER=X-Client-Cert
# QUELLDAP_TLS_CLIENT_CA_FILE=C:\certs\client-ca.crt
# QUELLDAP_MTLS_REQUIRE_FOR_CLIENTS=true

# --- HTTPS ------------------------------------------------------------------

# QuellDAP only answers over HTTPS. `python -m app` serves TLS on this address and port.
# QUELLDAP_HOST=0.0.0.0
QUELLDAP_PORT=443

# Development only (run.bat / run.sh, dev UI): where the dev server sends /api calls.
# Default: https://127.0.0.1:<QUELLDAP_PORT>. Set it to another server's URL and
# run.bat/run.sh start only the UI here. The built UI does not read this; on a split
# install it reads config.json next to the UI (see docs/split-deployment.md).
# QUELLDAP_BACKEND_URL=https://127.0.0.1:443

# The HTTPS certificate and its key. Set them on the Settings page of the Admin UI, which
# stores them in the database, checks them and keeps the previous pair for rollback. These
# values are the first-run default: they are used until a certificate is saved in the UI.
# Without any certificate, QuellDAP makes a self-signed one at start.
# QUELLDAP_TLS_CERT_FILE=C:\certs\quelldap.crt
# QUELLDAP_TLS_KEY_FILE=C:\certs\quelldap.key

# Only if the key file is encrypted. Saved in the UI, encrypted with QUELLDAP_SECRET_KEY.
# QUELLDAP_TLS_KEY_PASSWORD=

# Development only: serve and accept plain HTTP.
# QUELLDAP_ALLOW_HTTP=true

# --- LDAP directory (read-only, for Jira, GitLab, Outlook address books...) --
# Set on the Settings page of the Admin UI: on/off, ports, base DN, and the certificate
# (generate one, or upload your own; Download gives the file to trust in Jira, Grafana, GitLab).
# Restart QuellDAP after changing them. These variables are used until the settings are saved.

# The listener itself runs in the UI server, not the API. Turn it on there with
# QUELLDAP_UI_LDAP_ENABLED=true in the UI server's environment (see packaging/ui.env.example).
# The LDAPS port defaults to 636 (QUELLDAP_UI_LDAP_LDAPS_PORT).
# QUELLDAP_LDAP_ENABLED here only shows the listener state on the Settings page.

# LDAPS port of the listener (used by the Settings page; the UI server reads its saved value).
# QUELLDAP_LDAPS_PORT=636

# Plain LDAP port; StartTLS is required on it. 0 turns it off.
# QUELLDAP_LDAP_PORT=389

# Naming context. Default: worked out from the OU paths.
# QUELLDAP_LDAP_BASE_DN=DC=corp,DC=example,DC=com

# Listener certificate and key. Default: the HTTPS certificate (the Admin UI generates or
# uploads one in <data>\tls).
# QUELLDAP_LDAP_TLS_CERT_FILE=C:\certs\ldap.crt
# QUELLDAP_LDAP_TLS_KEY_FILE=C:\certs\ldap.key

# Address the LDAP listener binds to.
# QUELLDAP_LDAP_HOST=0.0.0.0

# Largest page, and largest unpaged result.
# QUELLDAP_LDAP_MAX_PAGE_SIZE=1000

# Seconds before an idle connection is closed.
# QUELLDAP_LDAP_IDLE_TIMEOUT_SECONDS=900

# Most connections open at once.
# QUELLDAP_LDAP_MAX_CONNECTIONS=1000

# Development only: allow binds and searches without TLS.
# QUELLDAP_LDAP_ALLOW_PLAIN=false

# --- Storage ----------------------------------------------------------------

# SQLite file, created with its folder and migrated on first start. Used when DATABASE_URL is empty.
# A relative path resolves against backend/ (where this .env lives), not the working directory.
QUELLDAP_DB_PATH=./data/quelldap.db

# The Database card on the Settings page can switch to another database: it tests the connection,
# optionally copies the data, and writes this line for you.
# Or PostgreSQL / MySQL / MariaDB (create an empty database first):
# QUELLDAP_DATABASE_URL=postgresql://quelldap:secret@db1/quelldap
# QUELLDAP_DATABASE_URL=mysql://quelldap:secret@db1/quelldap
# QUELLDAP_DATABASE_URL=mariadb://quelldap:secret@db1/quelldap

# Optional failover, used when the primary is unreachable.
# QUELLDAP_DATABASE_FAILOVER_URL=postgresql://quelldap:secret@db2/quelldap

# How the failover stays current:
#   standby: the database replicates by itself; we only switch (default)
#   mirror:  independent database; we write to both, queue what it misses
# QUELLDAP_DATABASE_FAILOVER_MODE=standby

# Optional disaster-recovery replica: used only when primary and failover are both down.
# QuellDAP is then read-only (sign-ins and LDAP searches work; edits and syncs pause).
# QUELLDAP_DATABASE_READ_REPLICA_URL=postgresql://quelldap:secret@dr/quelldap

# Seconds to wait before retrying a failed primary (0 = not until restart).
# QUELLDAP_DATABASE_FAILOVER_COOLDOWN_SECONDS=30

# Connections kept open per database.
# QUELLDAP_DATABASE_POOL_SIZE=10

# Seconds to wait when connecting to a database.
# QUELLDAP_DATABASE_CONNECT_TIMEOUT=5

# Try it without AD, using a built-in sample directory.
# QUELLDAP_DEMO_MODE=true

# --- Logs -------------------------------------------------------------------
# Logs always go to stdout.

# Also write them to files, rotated at 10 MB: quelldap.log (everything) and
# quelldap-errors.log (warnings and errors). With a file set, the console shows errors only.
# QUELLDAP_LOG_FILE=C:\QuellDAP\logs\quelldap.log

# Rotated log files to keep.
# QUELLDAP_LOG_FILE_BACKUPS=5

# Log level. Used only until the level is saved on the Settings page of the Admin UI,
# where it applies at once.
# QUELLDAP_LOG_LEVEL=INFO

# --- Updates ----------------------------------------------------------------
# The About page checks GitHub for a newer release (at most every 12 hours). Both settings
# can be changed on the Settings page of the Admin UI; these are used only until then.

# Turn the update check off (offline installs).
# QUELLDAP_UPDATE_CHECK_ENABLED=false

# Set by the Docker build to the release tag; you don't set it yourself.
# QUELLDAP_VERSION=

# --- UI -------------------------------------------------------

# Folder of the built Admin UI the backend serves. Default: frontend/dist.
# Empty on an API-only server (split install, where the UI runs on its own server).
# QUELLDAP_FRONTEND_DIST=

# --- UI-only server (python -m app.ui_server) --------------------------------
# Read from the environment by the UI server, not from this file. It serves the built UI
# and config.json from its folder (backendUrl = the API server's address). See
# docs/split-deployment.md.

# Folder with index.html and config.json. Default: frontend/dist (the "ui" folder beside
# quelldap-ui when packaged).
# QUELLDAP_UI_DIST=

# Address and port the UI server listens on.
# QUELLDAP_UI_HOST=0.0.0.0
# QUELLDAP_UI_PORT=443

# Certificate and key for HTTPS. The UI server refuses to start without them, as the API does.
# `python -m app.certs server` makes a test certificate.
# QUELLDAP_UI_TLS_CERT_FILE=
# QUELLDAP_UI_TLS_KEY_FILE=
# QUELLDAP_UI_TLS_KEY_PASSWORD=

# Development only: serve plain HTTP.
# QUELLDAP_UI_ALLOW_HTTP=true

# --- License ----------------------------------------------------------------

# The signed license file. Leave unset to use license.json in the data folder (next to the
# database). Upload and revert on the About page write to this same path; no restart is needed.
# A signed license is not a secret. Never put keys here. Relative paths are read from the backend folder.
#   Running from source:    QUELLDAP_LICENSE_FILE=./data/license.json
#   Installed Windows app:  QUELLDAP_LICENSE_FILE=C:\ProgramData\QuellDAP\license.json
#   Docker:                 QUELLDAP_LICENSE_FILE=/app/backend/data/license.json
# QUELLDAP_LICENSE_FILE=

# The online-check cache. Leave unset to keep it next to the license file as license_online.json.
# QUELLDAP_LICENSE_CACHE=

# Licensing server for the daily online check. Empty turns the check off.
# QUELLDAP_LICENSE_SERVER_URL=(set by default; leave as it is)

# Set to 0 to turn the online check off. Paid licences still need a check-in within 30 days, so this only
# helps free installs.
QUELLDAP_LICENSE_ONLINE_CHECK=1

# --- Secrets stored in the database -----------------------------------------

# Encrypts directory source bind passwords. On the first run, when this file is missing,
# QuellDAP generates one here and writes a copy to quelldap-secret-key-BACKUP.txt in the
# folder you started from. Move that backup off this machine. Keep it with your database
# backups: without this key the stored passwords cannot be read, and a restore cannot use them.
# To make one yourself, run:
#   python -m app.secret_box
# QUELLDAP_SECRET_KEY=

```
