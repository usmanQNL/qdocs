# First run and admin sign-in (for integrators)

This page walks through a clean checkout: what is created on the first start, how to sign in to
the Admin UI, and how the admin sign-in API works. The API reference is in
[`references/api.md`](../reference/endpoints.md) (section `admin-auth`).

## 1. First start creates the settings

`python -m app` (or `start.py`) creates `backend/.env` when it is missing. Two values are filled in
with new random values, and nothing is asked:

| Setting | What it is |
| --- | --- |
| `QUELLDAP_SECRET_KEY` | Encrypts the stored directory bind passwords. |
| `QUELLDAP_ADMIN_API_KEY` | The first admin's key. |

Both values are printed once in the console. The admin key is also saved in `backend/.env`. The
secret key is also written to a backup file, `quelldap-secret-key-BACKUP.txt`, in the same folder as
`.env`.

Save the admin key when it is printed. Keep the backup with your `.env` and your database backups.
If the secret key is lost, the stored directory passwords cannot be read again.

The first start also creates the SQLite database (`./data/quelldap.db` by default) and migrates it.

Environment variables that are already set are used as they are and are never replaced. An existing
`.env` is never given a new secret key, because that would make the stored passwords unreadable.

`backend/.env` and the backup file are gitignored. Do not commit them.

## 2. Sign in to the Admin UI

1. Open the Admin UI (for example `https://localhost:443` on a single server).
2. Sign in as the username `admin` (the first admin's username) with the admin key.
3. Change the key or add named admins from the Admin UI once you are in.

The sign-in calls `POST /api/admin-auth/login` with a JSON body:

```json
{ "username": "admin", "key": "<admin key>" }
```

It returns a session token. The Admin UI then sends that token with later calls. Once two-step
verification is on for an admin, the body also takes `"code"` (an authenticator or recovery code). A wrong username or key gives
`401`.

`POST /api/admin-auth/logout` ends the session. `GET /api/admin-auth/me` shows the admin the
session belongs to.

Scripts can use the admin key directly in the `X-API-Key` header instead of a session.

## 3. Check it works

```bash
curl -sk https://localhost:443/api/health
curl -sk -H "X-API-Key: <admin key>" https://localhost:443/api/admin/users
```

The first call shows the server is up. The second returns the user list (empty on a new install,
before any directory is connected).

## Notes

- Port and HTTPS settings are changed on the Settings page; restart after changing them.
- `QUELLDAP_ALLOW_HTTP=true` is for development only.
- Split installs: see [split-deployment.md](../install/split-deployment.md).
