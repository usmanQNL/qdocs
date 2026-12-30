# OpenID Connect samples

Each sample does the same three things: sends the browser to `/api/oidc/authorize` with PKCE,
exchanges the code at `/api/oidc/token`, and checks the ID token (signature, issuer, audience, expiry,
nonce). Ports: Node on 6100 (`oidc/nodejs`), Python on 6101 and Rust on 6102 (no server: they read the Return URL from the environment), vanilla-js on 6103 (serve the page on that port). Ports 6000 to 6003 are not used because Chromium refuses them (`ERR_UNSAFE_PORT`).

Set `QUELLDAP_BASE_URL`, `QUELLDAP_CLIENT_ID`, `QUELLDAP_CLIENT_SECRET` and `QUELLDAP_REDIRECT_URI`.

| Sample | Shows |
| --- | --- |
| `python/example.py` | Sign-in with `requests` and `PyJWT`. |
| `nodejs/example.mjs` | Sign-in with built-in `fetch` and `crypto` only (Node 22 or later). |
| `rust/` | Sign-in with `reqwest` and `jsonwebtoken`. |
| `vanilla-js/sign-in.js` | Browser start and callback with Web Crypto. The code exchange goes to your own server. |

What the samples do not cover yet: receiving the sign-out notices (see
[the cheatsheet, section 5b](../apps/oidc-guide.md#5b-receiving-sign-out-for-apps-that-share-the-session)),
and reading the second factor from `amr` before a high-value action. See
[docs/API.md](../apps/api-guide.md#hosted-sign-in-central-session-mfa-and-sign-out-oidc-apps-business-tier).

## Register app form (Admin UI, Client Apps > Register an app)

| Field | Value |
| --- | --- |
| Name | `OIDC example` |
| Description | optional |
| Allowed to | tick **OIDC** (the one for sign-in); leave the others unticked |
| Embedding origins | leave empty (not an embedded form) |
| Return URLs | `http://localhost:6100/auth/callback` (Node, port 6100) |
| Show in navbar | off |
| Launch URL | `http://localhost:6100/login` (used only if the navbar is on) |
| Login form | off (sign-in uses <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s own sign-in page) |

Copy the client ID and the secret the Admin UI shows (the secret appears once) into `.env`.

## First sign-in checklist

Work through these in order. Each one is a common reason a first sign-in does not reach the app.

1. **Return URL.** The app's Return URLs must list the exact callback, for example `http://localhost:6100/auth/callback`. The match is exact. An embedding origin is not needed for a plain OpenID Connect app.
2. **Scope.** The app's "Allowed to" includes **OpenID Connect**, which is the `oidc` scope.
3. **Access.** Give the app an access set and add the group your user belongs to. A group with no access set is refused at the app, with a "no access" page that names the app and not the reason.
4. **A user who changes their password.** A local user created with a temporary password must set a new password at first sign-in. After saving, the page says "Your password is saved" and, if the group is still missing, says that the account still needs a group. Add the group, then sign in again.
5. **Sign in.** Open the sample's `/login` page and sign in. The sample prints the claims it received.

If the sign-in fails, check the step that names the problem first. The messages above name the missing redirect URI, group or access set.
