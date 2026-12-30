# <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> API reference

Base URL: `https://<host>` (port 443; interactive docs at `/docs`). All bodies are JSON (the access checks also take form fields).
Plain HTTP is refused with `403` (see [Transport](#transport)).

Every endpoint, with its auth, licence feature and Admin UI screen, is listed in [references/api.md](../reference/endpoints.md), generated from the code by `python scripts/gen_api_list.py`. Keep that list current when an endpoint changes.

## Authentication

Every call needs **one** of these headers:

| Header | Value | Who |
|---|---|---|
| `Authorization` | `Bearer qdt_...` | A registered client app's token (from `POST /api/oauth/token`) |
| `X-API-Key` | `<key>` | Same token, or the admin key |

Plus `Content-Type: application/json` on every POST.

What each credential may call:

| Credential | `auth` | `directory` | `access` |
|---|---|---|---|
| Admin key (`QUELLDAP_ADMIN_API_KEY`) | yes | yes | yes |
| Client token (`qdt_...`) | if granted the `auth` scope | if granted `directory` | if granted `access` |

A fourth scope, `ldap`, lets a client app bind to the built-in LDAP directory.

### Get a client token

`POST /api/oauth/token`

Headers: `Authorization: Basic base64(client_id:client_secret)`
(or a form/JSON body with `grant_type=client_credentials`, `client_id`, `client_secret`).

```json
{ "access_token": "qdt_...", "token_type": "Bearer", "expires_in": 900,
  "scope": "auth directory access", "secret_rotation_due": false, "secret_rotate_after": "..." }
```

Tokens last 15 minutes by default (`token_ttl_minutes` in Settings).
`POST /api/oauth/rotate-secret` (same headers) issues a new secret; the old one works for the grace window (24h default).

If the app is set to **require a certificate** (or `QUELLDAP_MTLS_REQUIRE_FOR_CLIENTS=true` is set for every app),
both calls, and every call made with the token, must come over mutual TLS with one of the app's registered
client certificates. `python -m app.certs fingerprint <file.crt>` prints the SHA-256 to register.

---

## 1. User / password validation

`POST /api/auth/validate` — scope `auth`, over HTTPS only (refused on plain HTTP)

A live LDAP bind for AD users, the stored hash for local users. Repeated failures per account return `429`.

The password is sent **encrypted** by default:

1. `GET /api/auth/public-key` returns a JWK set. Use the first key; cache it for at most a day.
2. Encrypt `{"password": "...", "nonce": "<random, single use>", "iat": <unix seconds>, "username": "<optional>"}`
   as a compact JWE (RSA-OAEP-256 + A256GCM) and send it as `password_jwe`.

```json
{ "username": "m@q.com", "password_jwe": "eyJ...", "include_groups": false }
```

An envelope older than 60 seconds, reused, or made for a different `username` is rejected with `400`.
A plain `password` field is refused unless an admin turned off "require encrypted password" in Settings.

`username` may be sAMAccountName, `DOMAIN\sam`, UPN or mail (mail only for cached users).

```json
{ "valid": true, "reason": "ok", "detail": null,
  "user": { "id": "...", "mail": "m@q.com", "displayName": "..." },
  "groups": [ ... ] }
```

`reason`: `ok`, `invalid_credentials`, `account_restricted` (locked, disabled, expired; `detail` says which) or `error`.

A local account that must change its password (flagged at creation or by an admin reset, or expired) gets `account_restricted` with `detail` `user must reset password` or `password expired` when its password is right. Sign-in never finishes for it until the password is changed. The hosted login form and OIDC/SSO sign-in show a set-new-password step, then continue to the app. The embedded form returns HTTP 409 `password_change_required` with a `changePasswordUrl`. The LDAP listener refuses the bind with `Invalid credentials: password change required, set a new password at <QuellDAP public URL>/change-password`. AD accounts are never changed here.
`user` appears only when valid; `groups` only with `include_groups: true`. `503` if AD is unreachable.

`POST /api/auth/change-password` (scope `auth`) takes the same body plus `new_password_jwe` (or `new_password`)
and changes a **local** user's password. AD users change their password in AD.

### Self-service (people, no app key)

These are for the public pages `/account` and `/change-password`, where a person signs in with their own password.
There is no session: the password is checked on every call, with the same lockout and per-address throttling as sign-in.

- `POST /api/self/profile` takes `username` and `password_jwe` (or `password`). It returns `user`, `groups` (AD and local, with `membership` and `source`) and `password` (`managedBy`, plus `changedAt`, `expiresAt` and `policy` for local users). `401` for a wrong password, `403` when the account is disabled or must change its password, `404` when a valid AD user is not in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s cache.
- `POST /api/self/change-password` takes the same body plus `new_password_jwe` (or `new_password`). Local users only.

## 2. Does the user hold a value on this app?

Values come from the groups attached to the app (see the app's edit form). A user gets the union of
the values of every attached group they are in, directly or nested.

`POST /api/access/check` — any registered app's own token

JSON, or form fields (`application/x-www-form-urlencoded`):

```json
{ "user": "m@q.com", "value": "EDIT" }
```

`user` may be email, UPN, sAMAccountName or GUID. `value` is one word, case-insensitive.

```json
{ "allowed": true, "permissions": ["VIEW", "EDIT"] }
```

`allowed` is false for anything not held, including a word no attached set declares, and for a user in no
attached group. An unknown user gets `allowed: false` with `reason: "user_not_found"`.

## 3. Every value the user holds on this app

`POST /api/access/values` with `{ "user": "m@q.com" }` — any registered app's own token.
Cache the result for the session.

```json
{ "allowed": true, "permissions": ["VIEW", "EDIT", "DELETE"] }
```

`permissions` is one deduplicated list, in the order the app's sets declare the words. It is empty when
the user is in no attached group. `allowed` is false in that case.

## 4. User / group membership (is the user in this group?)

`GET /api/users/{user}/is-member/{group}` — scope `directory`

`{group}`: AD GUID, DN, sAMAccountName, cn or mail; local groups as `custom:<id>` or `custom:<name>`.

```json
{ "user": "<guid>", "group": { ... }, "member": true, "membership": "nested", "via": [ ... ] }
```

## 5. User memberships (all groups the user is in)

`GET /api/users/{user}/member-of?nested=true&source=AD` — scope `directory`

- `nested` (default `true`): include groups reached through other groups.
- `source` (optional): `AD` or `local`.

```json
{ "user": { ... }, "total": 12,
  "groups": [{ "name": "...", "source": "AD", "membership": "direct" }, ...] }
```

## 6. User details

`GET /api/users/{user}` — scope `directory`

`{user}`: GUID, sAMAccountName, `DOMAIN\sam` (URL-encode the `\` as `%5C`), UPN, mail or DN.

```json
{ "id": "...", "dn": "...", "sAMAccountName": "...", "userPrincipalName": "...", "mail": "...",
  "displayName": "...", "givenName": "...", "sn": "...", "department": "...", "title": "...",
  "departmentId": "dept:5", "accountExpiresAt": null, "accountExpired": false, "external": false,
  "enabled": true, "deleted": false, "objectSid": "...", "userAccountControl": 512,
  "whenChanged": "...", "uSNChanged": "...", "syncedAt": "...", "attributes": { ... } }
```

Search: `GET /api/users?q=&department=&department_id=&include_disabled=&limit=50&offset=0`.

`accountExpiresAt` is when the account ends (UTC), or `null`. After it, `accountExpired` is `true` and a local
account cannot sign in. For AD users it is copied from AD, which enforces it.

`external` is `true` for vendors, clients and other outsiders: everyone who is in an external group, directly or through
another group. It stays `true` after they leave the group, and after the group is unmarked or deleted, until
an admin removes it with `DELETE /api/admin/users/{user}/external` (409 while they are in an external group). Without
the key, the server is too old to know.

Groups (scope `directory`): `GET /api/groups`, `GET /api/groups/{group}`, `GET /api/groups/{group}/members`,
`GET /api/groups/{group}/member-of`.

Every group has `external`. `true` means an admin marked it as a group of vendors, clients or other outsiders; only
local groups can be marked. A group inside an external group is external too, whatever its own `external` says. When
the field is missing, the server is older than this mark: don't read that as "not external".

---

## 7. Change feed

`GET /api/changes?since=<cursor>&types=user,group,department,membership&limit=500` (scope `directory`)

Leave out `since` the first time to load everything. Save `cursor` after each page and send it as `since` the next
time. While `hasMore` is `true`, ask again at once. Then ask about once a minute; <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> looks for changes at most
every 10 seconds.

```json
{ "cursor": "...", "hasMore": false, "items": [
  { "type": "user", "id": "<guid>", "change": "upsert", "status": "active", "changedAt": "2026-12-27T10:00:00Z",
    "data": { "displayName": "...", "mail": "...", "departmentId": "dept:5", "accountExpiresAt": null, ... } },
  { "type": "department", "id": "dept:5", "change": "upsert", "status": null, "changedAt": "...",
    "data": { "id": "dept:5", "name": "Sales", "description": null, "ownerId": "<guid>" } },
  { "type": "membership", "id": "...", "change": "delete", "status": null, "changedAt": "...",
    "data": { "groupId": "custom:7", "memberId": "<guid>", "memberType": "user" } } ] }
```

- Each object comes once, in its latest state, however often it changed. Applying an item twice does no harm.
- User `status` is `active`, `disabled`, `expired` or `deleted`. End the person's access for anything but `active`.
  `data` is `null` for deleted users and for users disabled in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>.
- User `data.external` says whether the person is an outsider (section 6). Use it instead of working it out from groups: it
  stays set after they leave.
- Memberships are direct ones only. A group in a group comes as `memberType: "group"`; follow it in your app.
- Group `data` has `external` (section 6). Marking or unmarking a group sends it again.
- Secret groups never appear. People who are in one through another group appear as members of that other group.
- `410` means the cursor can no longer be used: it is more than 90 days old, or the server was restored from a
  backup. Load everything again without `since`, then remove local objects that did not come.
- After you copy a SQLite database file back by hand instead of using `python -m app.backup restore`, make apps load
  everything again. <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> cannot see that the file went back in time.

## 8. Departments

`GET /api/departments?q=&include_empty=false&limit=50&offset=0` and `GET /api/departments/{id or name}` (scope `directory`)

```json
{ "id": "dept:5", "name": "Sales", "description": "...", "userCount": 12,
  "owner": { "id": "<guid>", "name": "Jane Roe", "mail": "...", "active": true } }
```

Store the `id`. It stays the same when the department is renamed, and earlier names still find the record. List its
people with `GET /api/users?department_id=dept:5`. `owner` is `null` when none is set.

Admins manage records at `/api/admin/departments`: `POST` `{name, description, owner}`, `PATCH /{id}`, `DELETE /{id}`
(409 while anyone is in it) and `POST /{id}/merge` `{"from": "dept:9", "takeName": false}`, which moves the people of
`dept:9` here and removes it.

## 9. End dates on local accounts

`accountExpiresAt` on `POST /api/local/users` and `PATCH /api/local/users/{user}` (admin). A plain date
(`2027-01-31`) lasts through that day in the server's time zone. An ISO date and time is used as it is. `null` or an empty
string removes it. A bad date answers `422`.

After the end date, password checks answer `account_restricted` with "account expired", hosted sign-in, SAML and LDAP binds are
refused, and the person's central session ends.

## 10. QuellGather check

`GET /api/quellgather/support` with a setup token or the app's own token.

```json
{ "feature": "quellgather-support", "supported": true, "requiredTier": "Business", "version": "..." }
```

It answers `200` for any good credential. `supported` is `false` when the licence does not have the feature.

## 11. Navbar tiles

`POST /api/access/apps/user` `{"user": "m@q.com"}` with the app's own token lists the tiles this person may open.

```json
{ "apps": [ { "id": 7, "name": "QuellGather", "intro": null, "logo": "data:image/svg+xml;base64,...",
              "launchUrl": "https://gather.example.com/", "product": "quellgather" } ] }
```

Only tiles the licence covers are listed. A customer's own apps (`product` is `null`) need `custom-login-form-and-navbar`
(Premium). QuellGather needs `quellgather-support` (Business). With neither feature it answers `402`.

To give QuellGather its tile, register its app with these fields, or set them later with `PATCH /api/clients/{id}`. A
setup token with the `setup` scope may do both:

```json
{ "name": "QuellGather", "scopes": ["directory", "oidc"], "redirect_uris": ["https://gather.example.com/auth/callback"],
  "product": "quellgather", "launch_url": "https://gather.example.com/", "show_in_navbar": true }
```

The launch URL must be on the same site as a return URL or an embedding origin. A second app with the same `product`
is refused with `422`. People see the tile only if they may sign in to the app, as with every tile.

---

## Quick reference

| # | What | Method | Path | Scope |
|---|---|---|---|---|
| – | Get token | POST | `/api/oauth/token` | client id + secret |
| – | Rotate secret | POST | `/api/oauth/rotate-secret` | client id + secret |
| – | Password encryption key | GET | `/api/auth/public-key` | `auth` |
| 1 | Validate password | POST | `/api/auth/validate` | `auth` |
| 1b | Change local password | POST | `/api/auth/change-password` | `auth` |
| – | Person's own account and groups | POST | `/api/self/profile` | none (own password) |
| 2 | Has a value on this app | POST | `/api/access/check` | any app |
| 3 | Every value on this app | POST | `/api/access/values` | any app |
| 4 | Is member of group | GET | `/api/users/{user}/is-member/{group}` | `directory` |
| 5 | All memberships | GET | `/api/users/{user}/member-of` | `directory` |
| 6 | User details | GET | `/api/users/{user}` | `directory` |
| 7 | What changed | GET | `/api/changes` | `directory` |
| 8 | Departments | GET | `/api/departments`, `/api/departments/{id or name}` | `directory` |
| 10 | QuellGather check | GET | `/api/quellgather/support` | setup token or any app |
| 11 | Navbar tiles for a person | POST | `/api/access/apps/user` | any app |
| 6b | Person's signed-in sessions | GET | `/api/self/sessions` | central session cookie |
| 6c | End one of my sessions | POST | `/api/self/sessions/{id}/end` | central session cookie |
| 6d | Sign out everywhere | POST | `/api/self/sessions/end-all` | central session cookie |

Errors: `400` bad or stale `password_jwe`, `401` missing/invalid/expired credentials (or a required client
certificate missing), `403` scope not allowed, plain HTTP, or not called with an app's own token, `404` user or group not found,
`429` too many failed logins, `503` AD unreachable.

---

## Transport

- **HTTPS only.** `python -m app` serves TLS on `QUELLDAP_PORT` (443) with the certificate saved on the
  Settings page (HTTPS certificate; `QUELLDAP_TLS_CERT_FILE` / `QUELLDAP_TLS_KEY_FILE` are the first-run default) and adds HSTS. Behind IIS/nginx terminating TLS, list the proxy in
  trusted proxies on the Settings page (Network and HTTPS). `QUELLDAP_ALLOW_HTTP=true` is for development only.
- **HTTP redirect (optional).** The redirect port (Settings → Network and HTTPS; `QUELLDAP_HTTP_REDIRECT_PORT` is the first-run default, 0 = off) adds a plain-HTTP listener that sends
  browsers (`GET`/`HEAD` outside `/api`) to HTTPS with a `301`. API calls and other methods on it get `403`,
  never a redirect: their credentials have already crossed the network in clear.
- **Mutual TLS.** The client CA file (Settings → Client certificates) makes the server ask callers for a client certificate
  (browsers without one still connect). Per app, "require certificate" enforces it;
  the "require a certificate from every app" switch on the same page enforces it for every app (needs a license with client-certs).
- **Test certificates:** `python -m app.certs ca`, `server --host <name>`, `client --name <app>`,
  `fingerprint <file.crt>`.
- **Development:** `python -m app --reload` restarts on code changes (no redirect listener in this mode).

## Hosted sign-in: central session, MFA and sign-out (OIDC apps, Business tier)

Every sign-in through <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s own sign-in page uses the central <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> session, so one sign-in covers every connected app. Custom login forms never use it. The
app-side guide is [docs/sso/OIDC-CHEATSHEET.md](../apps/oidc-guide.md); this section lists the endpoints.

* `GET /api/oidc/authorize`: accepts `prompt` (`login`, `none`), `max_age` (seconds) and `acr_values`. `acr_values=urn:quelldap:acr:mfa` forces a second factor. With `prompt=none` the result is `login_required` or `interaction_required` (redirected to `redirect_uri`).
* `POST /api/oidc/authorize`: checks the password. Strict apps then show a code page (`/api/oidc/step-up`).
* `POST /api/oidc/step-up`: checks the authenticator or recovery code. Shares the lockout counter with the password, and a wrong code leaves the same page.
* `POST /api/oidc/continue`: continues after the first-sign-in authenticator setup. Bound to the exact authorize request.
* ID token claims: `amr` (`["pwd"]` or `["pwd","otp"]`) and `acr` (`urn:quelldap:acr:pwd` or `urn:quelldap:acr:mfa`).
* Discovery (`/.well-known/openid-configuration`) advertises `backchannel_logout_supported`, `backchannel_logout_session_supported` and `frontchannel_logout_supported`.
* Central session (person, browser): `GET /api/self/sessions` lists the signed-in person's sessions (the central cookie is the only credential). `POST /api/self/sessions/{id}/end` ends one, and `POST /api/self/sessions/end-all` ends all of them.
* Scoped app URLs (app secret, server to server): `GET /api/sso/apps/{app_id}/users/{user_id}`, `GET /api/sso/apps/{app_id}/users/{user_id}/has-membership?group=…`. A call for another app is refused.
* `GET /api/sso/apps/{app_id}/account?return=…` (browser, needs the central cookie) and `GET /api/sso/apps/{app_id}/logout?return=…` (ends the session and notifies each app it reached, see below). `return` must be on the app's redirect allowlist.
* Sign-out notices to apps: a signed `logout_token` (RS256, the ID-token signing keys) is POSTed as form field `logout_token` to the app's back-channel URL. Its claims are `iss`, `aud` (client ID), `iat`, `exp` (two minutes), `jti`, `sub`, `sid` and `events` with `http://schemas.openid.net/event/backchannel-logout`. Front-channel apps get a hidden frame on the sign-out page with `iss` and `sid` query parameters. Failures are written to the activity log. They do not block sign-out, and retries are not built yet.
* Admin: `GET` and `PUT /api/oidc/apps/{pk}` take `mfaWindowMinutes` (1 to 1440, default 500 for a new app; existing apps keep their value), `backchannelLogoutUri` and `frontchannelLogoutUri` (HTTPS, or plain HTTP for localhost).

## Hosted login form (Business tier)

Each app has a login mode, `loginMode` on `PUT /api/login/apps/{id}`: `supplied` (<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s login form, the default) or `custom` (the app collects the password itself through the embedded form). A custom app can't share the central sign-in session: `PUT /api/login/apps/{id}/hosted` refuses `hostedSso: true` for it, and switching the mode to custom turns the session off.

For apps that cannot use OIDC or SAML. Users sign in on <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s login form and the app gets an
AES-256-GCM token back by POST. The full token format, the checks an app must make and the samples
are in [examples/login-form](../apps/login-form.md).

* `GET /login-form?app_id=<client ID>&state=<state>`: the sign-in page.
* `POST /login-form`: checks the password; on success returns an auto-submitting form that posts `token` and `state` to the app's Return URL.
* Admin: `GET` and `PUT /api/login/apps/{id}` (`loginAcceptUrl`, `sources`; the login key is returned once, when the form is first turned on), `POST /api/login/apps/{id}/rotate-key`.
* Hosted sign-in for login-form apps: `POST /login-form/step-up` (the authenticator code when the app requires MFA), and `PUT /api/login/apps/{id}/hosted` (`mfaWindowMinutes`). A signed-in person skips the password on `GET /login-form` unless a second factor is due. The token carries `amr`.
* Admin: `GET` and `PUT /api/login/sources/{source_id}/reset-message` (sanitized HTML, at most 200 characters; the response includes the preview).

## Stored AD passwords (verifiers), admin

<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> can keep an Argon2id hash of an AD password from a successful AD sign-in (Business tier, `ad-password-verifier`), so the next sign-in can be checked without AD. The status below is judged from sync data and age only. <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> never tests the password against AD here.

* `GET /api/admin/users/verifier-status`: `{"items": {<guid>: {"status": "valid" | "expired" | "needs_refresh", "capturedAt": ...}}}`. Users not listed have none.
* `DELETE /api/admin/users/{ident}/verifier`: remove one user's stored password. The next sign-in goes to AD. 409 when there is none or the account is local. The Users page bulk action calls this per selected user.
* Lifetime: `verifier_max_age_hours` in Settings (default 24, range 1 to 720). Past it, the status is `expired`, and sign-in goes to AD.
* `needs_refresh`: a sync saw a newer `pwdLastSet` in AD than the one the hash was kept at.

## Two-step verification for people (Free)

Every person can turn on an authenticator app (TOTP) for their own account, local or AD. The secret and recovery codes are kept in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> only.

* `POST /api/self/mfa/status`, `/begin`, `/confirm`, `/regenerate`, `/disable`: the account password (`password_jwe`) is checked on every call. Changing or turning off needs a current code or a recovery code.
* Admin: `GET` and `DELETE /api/admin/users/{ident}/mfa` (view, and turn off for someone who lost their authenticator).
* Login form: `GET` and `POST /login-form/forgot`, then `POST /login-form/reset`, for local accounts with two-step verification on (Business tier, `sso`). The ticket is one-time and valid for 10 minutes.
* Two-step verification is mandatory. A sign-in without it issues nothing: the hosted form and OIDC redirect (303) to `/mfa-setup?ticket=…`, and the embedded form answers 409 `mfa_setup_required` with `setupUrl` and `links`. `GET/POST /mfa-setup/start` (public) checks the username and password first (throttled per address and per account) and then redirects to the setup page. `GET /api/embed/apps/{id}/links?state=` returns `setupUrl`, `resetUrl` and `changePasswordUrl` for custom forms. Account page: `POST /api/self/mfa/setup-ticket` returns `{"url": "/mfa-setup?ticket=…"}`, 409 when already on.
* `GET` and `PUT /api/admin/mfa-rules` (`allowNetworks`, CIDR list, empty = anyone, limits who can open the setup pages; `cooloffMinutes`, default 30, 0 to 1440: after turning it on, a person cannot turn it off, and `POST /login-form/forgot` gives no reset until it ends; admins are not held back).
* Reset link: `GET/POST /login-form/forgot` asks for the username and the authenticator code for every account. Local accounts then get the set-password form. AD accounts are redirected (303) to the source's password reset address, or shown the admin's reset message. Turning two-step verification on or off, an admin MFA reset and a reset email the person when SMTP is connected, otherwise only the admin alert is sent.
* `POST /api/self/profile` includes `mfa: {"firstLogin": bool, "enrolled": bool}`. `firstLogin` is true only for a local account that has never signed in and has no two-step verification yet.
* Setup tickets are one-time and valid for 30 minutes. A wrong code on the setup page keeps the secret already shown.

## Embedded sign-in form

A web component, `examples/embedded-login/quelldap-login.js`, shows the branded sign-in form inside your own page. It calls `POST /api/embed/login` and `POST /api/embed/login/step-up` from the browser. Both accept only the origins registered for the app (Client apps, Edit, Sign-in). See `examples/embedded-login/README.md`.

Your own form is supported too: your page draws it and calls the same endpoints, with the headless helper `examples/custom-login/quelldap-auth.js`. The password still goes only to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. The app's embedding origins are the one registry for the app: its OIDC/SSO Return URLs, return URLs and Return URL must each sit on one of them, and the API refuses any other. There is no server-side password route that takes an app secret.
