# OpenID Connect cheat sheet (<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>)

For apps that run their own sign-in and sign-out pages and use <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> only as the identity provider. Apps that use <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s pages do not need this.

**Trade-off:** an app that runs its own sign-in page does not join <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s shared sign-in session. Its users sign in again there.

## What your admin gives you

Ask the <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> admin for these when the app is registered on the Client apps page:

| Item | Where it goes | Notes |
| --- | --- | --- |
| <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> URL | `QUELLDAP_URL` | For example `https://quelldap.example.com`. |
| Client ID | `QUELLDAP_CLIENT_ID` | Starts with `qdl_`. |
| Client secret | `QUELLDAP_CLIENT_SECRET` | Starts with `qds_`. Shown once. Keep it on the server. |
| Client certificate package | `QUELLDAP_CLIENT_P12` (file path) | One PKCS#12 (`.p12`) file per app. It holds the app's client certificate, its private key and the listener's CA chain. Needed only when the admin requires a client certificate (mutual TLS). |
| Package password | `QUELLDAP_CLIENT_P12_PASSWORD` | Given with the `.p12` file. Keep it in `.env`, never in code. |

Keep the `.p12` file and its password out of source control. Ask for a new package if the key is lost.

## Endpoints

Replace `https://quelldap.example.com` with your <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> base URL.

| Purpose | Method and path |
| --- | --- |
| Discovery | `GET /.well-known/openid-configuration` |
| Signing keys | `GET /api/oidc/jwks` |
| Sign-in page (browser) | `GET /api/oidc/authorize` |
| Sign-in submit (browser) | `POST /api/oidc/authorize` |
| Code for tokens (server) | `POST /api/oidc/token` |
| User info (server) | `GET` or `POST /api/oidc/userinfo` |

The app must be registered with the `oidc` scope, and its Return URL must match exactly one of its registered URIs.

## 1. Start sign-in (browser redirect)

`GET /api/oidc/authorize?` with these query parameters:

| Parameter | Required | Meaning |
| --- | --- | --- |
| `client_id` | yes | The app's `qdl_…` client ID |
| `redirect_uri` | yes | Exact match with a registered URI |
| `response_type` | yes | `code` |
| `scope` | yes | `openid` plus `profile email` as needed |
| `state` | yes | Random, at least 16 characters. Check it on return |
| `nonce` | yes | Random. Check it in the ID token |
| `code_challenge` | yes | PKCE, `BASE64URL(SHA256(verifier))` |
| `code_challenge_method` | yes | `S256` only |
| `prompt` | no | `login` forces the password again. `none` never shows the page |
| `max_age` | no | Seconds. Requires a sign-in no older than this |

**Success:** the browser is redirected to `redirect_uri?code=…&state=…`.

**First sign-in of a local account:** before the redirect, <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> shows a short notice to set up an authenticator app. The user continues from that page, and then the redirect happens. Your app does not need to do anything for this step. The page posts to `/api/oidc/continue`, which <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> handles.

**Failure on the page:** the sign-in page shows the reason (wrong password, locked, must change password, and so on). A link to forgot password is shown if the app has a login-accept URL.

**Failure with `prompt=none`:** redirect to `redirect_uri?error=login_required&state=…`.

**Other errors before the redirect:** a plain error page. These are not sent to `redirect_uri`, because it can't be trusted yet.

## 2. Exchange the code (server to server)

`POST /api/oidc/token`, `Content-Type: application/x-www-form-urlencoded`, with HTTP Basic auth using `client_id:client_secret`.

| Field | Value |
| --- | --- |
| `grant_type` | `authorization_code` |
| `code` | From step 1 |
| `redirect_uri` | Same as step 1 |
| `code_verifier` | The PKCE verifier |

**Success (200):**

```json
{
  "access_token": "eyJ…",
  "token_type": "Bearer",
  "expires_in": 900,
  "scope": "openid profile email",
  "id_token": "eyJ…",
  "sso_links": {
    "account_url": "…/api/sso/apps/qdl_…/account",
    "user_url": "…/api/sso/apps/qdl_…/users/{guid}",
    "membership_url": "…/api/sso/apps/qdl_…/users/{guid}/has-membership",
    "logout_url": "…/api/sso/apps/qdl_…/logout"
  }
}
```

`sso_links` is present only for apps with hosted sign-in on.

**Failure (400):** `{"error": "invalid_grant", "error_description": "…"}`. A code is single-use and expires quickly.

## 2b. Second factor (MFA) and the `acr_values` parameter

Your admin can require a second factor for your app. The person then enters a six-digit code (or a recovery code) on <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s page after the password. Nothing changes in your code, except that the ID token tells you what was used:

| Claim | Meaning |
| --- | --- |
| `amr` | The methods used, for example `["pwd"]` or `["pwd", "otp"]` |
| `acr` | `urn:quelldap:acr:pwd` (password only) or `urn:quelldap:acr:mfa` (password plus a code) |

To require the second factor for one sign-in, add `acr_values=urn:quelldap:acr:mfa` to the step 1 query. <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> then asks for the code, even if your app does not require MFA in general. Check the `acr` claim in step 3 before you trust a high-value action.

The code is asked again only when the validity window has passed, and it covers every app that shares the same session. Someone who has not set up an authenticator is taken through setup first, for both local and AD accounts.

## 3. Check the ID token

1. Fetch the keys from `/api/oidc/jwks` (cache them, and refetch when a `kid` is unknown).
2. Verify the signature (RS256) against the key with the token's `kid`.
3. Check `iss` equals the <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> base URL, `aud` equals your `client_id`, and `exp` is in the future.
4. Check `nonce` equals the value you sent.
5. Check `state` on the redirect equals the value you sent.

## 4. User info

`GET /api/oidc/userinfo` with `Authorization: Bearer <access_token>`. Returns the claims for that user.

With the `groups` scope, `groups` is a list of objects, in both the ID token and userinfo:
`{"id": "ad:<guid>", "name": "Finance", "source": "directory", "attributes": {}}`. Local groups have IDs such as `custom:7`.
Store permissions by `id`: it stays the same when the group is renamed. Names stay in the list for apps that use them.
SAML has the same IDs in the `groupIds` attribute, in the same order as `groups`.

Custom user attributes that an admin has marked for exposure (off by default) come back in an `attributes` object, in both the ID token and userinfo. Attributes that are not exposed are never sent. Example: `"attributes": {"cost_centre": "CC-42"}`. Only user attributes are sent this way; group and app attributes are not.

## 5. Sign out

Send the browser to `logout_url` from `sso_links`, with `return=` set to one of your registered Return URLs. <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> ends the shared session. Your own session is yours to end.

## 5b. Receiving sign-out (for apps that share the session)

When someone signs out here, <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> can tell your app:

- **Back-channel (recommended):** <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> sends a POST to your logout URL with form field `logout_token`. The token is a signed JWT (RS256, same keys as the ID token). Check its signature against `/api/oidc/jwks`, check `iss`, check `aud` equals your `client_id`, and check `exp`. Check that `events` contains `http://schemas.openid.net/event/backchannel-logout`. Then end your local sessions for `sub` (the user) or `sid`. Answer with any 2xx status. Tokens are short-lived (two minutes), so a replay is not useful.
- **Front-channel:** <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> loads your logout URL in a hidden frame with `iss` and `sid` query parameters. Clear your local session cookie for that browser and return a page.

Your admin sets these two URLs on the app's settings. Apps that keep their own sessions can leave both empty.

## Security rules

- Always use PKCE with `S256`.
- Never accept a `redirect_uri` that is not registered.
- Never send the password to your own server. Only <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s page sees it.
- Store the client secret server-side only.
