# Split deployment: API and Admin UI on separate servers

The default install runs the API and the Admin UI together on one server. A split install
runs the API on one server and the UI on another, for example when the API sits in a
server zone and the UI is reached from the office network.

## Layout

| Server | Runs | Settings |
| --- | --- | --- |
| API server | `python -m app`, with `QUELLDAP_FRONTEND_DIST` empty | `backend/.env`, and the Settings page |
| UI server | `python -m app.ui_server` | `QUELLDAP_UI_DIST`, `QUELLDAP_UI_HOST`, `QUELLDAP_UI_PORT`, and `config.json` in the UI folder |

The UI server needs no database and does not read `backend/.env`.

## Install packages

Every release ships one set of packages. Pick the one for the role on each server.

| Role | Windows | Linux (.deb or .rpm) | Docker |
| --- | --- | --- | --- |
| Full (API and Admin UI on one server) | the installer, role **Full** | `quelldap` (installs both below) | `docker compose up` |
| API only | the installer, role **Backend** | `quelldap-api` | `packaging/Dockerfile.backend` |
| Admin UI only | the installer, role **Frontend** | `quelldap-ui` | `packaging/Dockerfile.ui` |

- **Windows:** one installer, `quelldap-<version>-windows-x64-setup.exe`. It asks for the role.
  The services are `quelldap-api` (API) and `quelldap-ui` (Admin UI), run by WinSW. Settings:
  `C:\ProgramData\QuellDAP\.env` (API) and `C:\ProgramData\QuellDAP\ui.env` (Admin UI).
  The Frontend role asks for the API address and writes `ui-server\ui\config.json`.
- **Linux:** `quelldap-api` runs `/usr/lib/quelldap-api/quelldap` as the `quelldap-api` systemd
  service. `quelldap-ui` runs `/usr/lib/quelldap-ui/quelldap-ui` as `quelldap-ui`. Settings:
  `/etc/quelldap/.env` and `/etc/quelldap/ui.env`. The API address is `backendUrl` in
  `/usr/lib/quelldap-ui/ui/config.json`. Install `quelldap` for a full install on one server, or
  install the two packages on their own. Start the services with
  `sudo systemctl start quelldap-api quelldap-ui`.
- **Docker:** two images, `quelldap-backend` and `quelldap-ui`. `docker-compose.yml` runs both.

The UI and the API must come from the same release (the UI refuses an API from another version).

**Shared key.** The API's `QUELLDAP_UI_SERVER_KEY` (in its settings file) and the UI server's
`QUELLDAP_UI_SERVER_KEY` must be the same value. The API generates one on its first start. On a
split install, copy it to the UI server's `ui.env`. The Docker compose file takes one value from `.env`.

**Upgrading from the earlier installers.** The Windows Full installer keeps its AppId, so it
upgrades in place and replaces the old single `QuellDAP` service. The separate Backend and
Frontend installers from earlier releases are replaced by the role choice; uninstall them first.
On Linux, the `quelldap-<version>` tarball and `install.sh` are gone: install the packages.

## What configures what

- **API server** (the backend package, or the API image): `backend/.env` and the Settings page.
  The API's database, HTTPS certificate and sign-in settings all live here.
  Ship `backend/.env.example` with it.
- **UI server** (the UI-only package): `ui.env` (`/etc/quelldap/ui.env` on Linux,
  `C:\ProgramData\QuellDAP\ui.env` on Windows: port, host and the server key; the HTTPS certificate comes from the API) and `ui/config.json` (the API address). The UI server has no database
  and does not read `backend/.env`. Ship `packaging/ui.env.example` with it.

## 1. API server

1. Install the backend and set `QUELLDAP_FRONTEND_DIST=` (empty) in `backend/.env`, so the
   API serves no UI.
2. Start the API as usual.
3. No CORS setting is needed. The browser calls only the UI server, which passes `/api` and the
   sign-in pages through to this API. The API must only be reachable from the UI server over HTTPS.

## 2. UI server

1. Build the UI (`cd frontend && npm ci && npm run build`), or use the UI package, and copy
   the `dist` folder to the UI server.
2. Create `config.json` in that folder:

   ```json
   {"backendUrl": "https://quelldap-api.corp.example.com"}
   ```

   `backendUrl` is the API server's address, with no trailing slash. Leave it empty when
   the UI and the API share a server.
3. Start the UI server:

   ```
   python -m app.ui_server
   ```

   It listens on `QUELLDAP_UI_HOST` (default `0.0.0.0`) and `QUELLDAP_UI_PORT` (default `443`).
   Its HTTPS certificate is held by the API: generate or upload it on the API's Settings page. At
   start the UI server fetches the certificate and key over HTTPS into memory and never writes
   them to disk. Until the API has one, it uses a temporary self-signed certificate, so it still
   starts. Restart the UI server after changing the certificate. Nothing is stored on the UI server.
   On Linux the PEM is handed to OpenSSL through an anonymous in-memory file. On Windows, where that
   is not available, a 0600 temporary file is created and deleted within the same call.

## Pass-through: the UI server is the only public address

When `backendUrl` is set, the UI server passes every API path through to the API server:
`/api/...` (Admin UI calls, app API calls, SSO: `/api/oidc`, `/api/saml`, `/api/auth`), the
hosted login form (`/login-form`), the two-step verification setup page (`/mfa-setup`) and
`/.well-known/openid-configuration`. Browsers and apps only talk to the UI server.

- The UI server talks to the API over HTTPS. Set `QUELLDAP_UI_BACKEND_CA_FILE` when the API uses a
  private certificate authority. `QUELLDAP_UI_BACKEND_INSECURE=true` skips verification (development only).
- Redirects and cookies from the API are returned to the browser unchanged, so SSO round trips work.
- Each proxied request carries `X-Forwarded-For` (the browser's real address, after any chain the
  browser sent), `X-Forwarded-Proto` and `X-Forwarded-Host`. The API reads them only when the UI
  server's address is listed in its **Trusted proxies** (Settings page). Without that, the API
  sees the UI server as the client, and activity logs and lockouts would show the wrong address.
- The API stays private: it can sit on a network with no public address, as long as the UI server
  can reach it over HTTPS.
- **UI server key.** The API generates `QUELLDAP_UI_SERVER_KEY` on its first run and writes it to
  `backend/.env`. Copy it into the UI server's `ui.env`. The UI server sends it with every request.
  The API believes the forwarded client address and certificate only when the key is valid; a
  browser's copies of those headers are dropped. The key grants no admin rights by itself. The
  Settings page shows its fingerprint and can regenerate it (restart the API, then update `ui.env`).
- **Client certificates (mTLS).** Set `QUELLDAP_UI_TLS_CLIENT_CA_FILE` on the UI server. It checks
  the client certificate chain during the TLS handshake and forwards only the SHA-256 fingerprint.
  The API then matches it against its registered apps.
- **Version check.** The UI server checks the API's version at start. If the API was unreachable,
  it checks again every 30 seconds. A mismatch found later returns 503 for API paths until the
  versions match, and the UI page still loads.
- The LDAP listener stays on the API server for now. Moving it to the UI server is the next step.

## LDAP on the UI server

With `QUELLDAP_UI_LDAP_ENABLED=true` in `ui.env`, the UI server runs the LDAP listener (LDAPS and
StartTLS). It is the only LDAP server in a split install. The API connects to AD and LDAP sources but
serves no LDAP clients.

- The listener holds no directory data and caches nothing. Each bind and search is sent to the API
  over HTTPS at `/api/ldap-relay`, with the UI server key. The API applies every rule (app secrets,
  client certificates, AD checks, throttling, and the person-bind and visibility settings).
- A bind returns a token that lasts 5 minutes and is tied to the client certificate. The token is
  kept only for that connection. When it expires, the client must bind again.
- Paged results are relayed. The API keeps no paging state: each page carries an opaque cookie that
  the client returns, and the API checks it against the query and the bind. Without paging, results
  are limited to the API's page size.
- The listener needs a licence with the `ldap-listener` feature. The API holds the licence and answers
  the UI server's check (at start and every minute). Until it does, binds are refused. The licence file
  can be placed in a folder with `QUELLDAP_LICENSE_DIR` on the API.
- The listener's certificate and key are uploaded in the Admin UI and stored on the API. The UI server
  fetches them into memory at start and every minute, and uses a temporary self-signed certificate
  until the API has one. Nothing is kept on the UI server's disk.
- Settings: `QUELLDAP_UI_LDAP_*` in `ui.env` (see `packaging/ui.env.example`): the port, host and limits.
- The API's Settings page shows whether bind tokens can be signed. They need `QUELLDAP_SECRET_KEY`.

## Versions must match

The UI server reads the release it was built from (`ui/version.json`) and asks the API for
its release (`/api/health`). When both are known and differ, the UI server refuses to start
and says so. Install the UI and the API from the same release. When the API does not answer,
or a build has no stamp (a source checkout), it starts with a warning.

`config.json` is read on every request, so changing the API address takes effect without a
restart. Keep this file when you replace the `dist` folder during an upgrade.

## Checking it works

- Open the UI address in a browser. The sign-in page should load.
- Sign in with the admin key. If the UI shows "The API server could not be reached", check
  `backendUrl` in `config.json` and that the UI server can reach the API over HTTPS.
- `https://<ui-host>/config.json` returns the `backendUrl` you set.

## Notes

- Packages and images are listed under "Install packages" above. The API build no longer
  serves the UI: the UI server does, in every role that includes it.
- Settings that the UI uses to reach the API (`backendUrl`) live in `config.json`, not in the
  database, because the UI needs them before it can reach the database.
- The dev server (`run.bat` / `run.sh` without `--prod`) still uses `QUELLDAP_BACKEND_URL`
  from `backend/.env` to choose the API it proxies to.
