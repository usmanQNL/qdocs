# LoggedInUser: drop-in sign-in for React, Python and Rust (and Node)

`<LoggedInUser>` signs the user in through <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> and hands the signed-in user to the page
as `loggedInUser`. Each app needs two pieces: the component in the page, and the server routes
that do the work. Both are drop-ins, so you do not write the OIDC or sealed-token wiring yourself.

| Language | Browser piece | Server piece |
| --- | --- | --- |
| React | (browser piece) `../react-lib` | `nodejs/loggedin-user.mjs` (Express) |
| Python | (any page; the component is React) | `python/quelldap/fastapi.py` (FastAPI; `pip install "quelldap[fastapi]"`) |
| Rust | (any page; the component is React) | `rust/src/loggedin_user.rs` (axum) |

The server piece gives the same six routes in every language: `/auth/login`, `/auth/callback`,
`/auth/login-state`, `/auth/login-token`, `/auth/me`, `/auth/logout` (JSON, this app only) and `/auth/sign-out` (the navbar form: ends this app, then <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> ends the shared session so every app signs out).

## Run the samples side by side

Each sample has its own port, so all three run at once. Register one client app per sample in the
Admin UI (Client Apps), with Return URL `http://localhost:<port>/auth/callback` and origin
`http://localhost:<port>`. Put the client ID and secret in that sample's `.env` (copy `.env.example`).

| Sample | Port | Folder | Run (PowerShell) |
| --- | --- | --- | --- |
| React | 5010 | `../react-lib/sample` | `npm install; npm run sample:build; npm run sample:start` (from `examples/react-lib`) |
| Python (FastAPI) | 5001 | `python` | `Copy-Item .env.example .env; py -m pip install -r requirements.txt; py -m uvicorn app:app --port 5001` |
| Rust (axum) | 5002 | `rust` | `Copy-Item .env.example .env; cargo run` |

**Easiest:** run `run.bat` (Windows) or `./run.sh` (Mac, Linux) in each sample's folder. It creates `.env` on the first run and stops so you can fill in the client ID and secret, then installs what is missing and starts the app. React's script is in `examples/react-lib/sample`.

**Name your command with `-r`.** The scripts default to `py` (Python), `node` (React) and `cargo` (Rust), with no guessing. If yours is named differently, pass it: `run.bat -r python`, `./run.sh -r python3`, `run.bat -r nodejs`. If the command is not found, the script says so and shows the flag to use, for example: `Python at "py" is not found. Use the -r flag to name the Python command on your setup. For example: ./run.sh -r python`.

Open the sample's URL and sign in. The Python and Rust pages show the same navbar as the React sample
(above the title, full width, grey bar, sign-in on the right).

Tests: Python `py -m pytest -q` (in `python`), Rust `cargo test` (in `rust`).

## Admin UI values for each sample

Enter these in Client Apps (one client app per sample). Field names are the Admin UI labels.

| Example | Embedding origins (one per line) | Return URLs (one per line) | Launch URL | Scope |
| --- | --- | --- | --- | --- |
| React sample (`react-lib/sample`) | `http://localhost:5010` | `http://localhost:5010/auth/callback` | `http://localhost:5010/` | `openid profile email groups` |
| Python (`loggedin-user/python`) | `http://localhost:5001` | `http://localhost:5001/auth/callback` | `http://localhost:5001/` | `openid profile email groups` |
| Rust (`loggedin-user/rust`) | `http://localhost:5002` | `http://localhost:5002/auth/callback` | `http://localhost:5002/` | `openid profile email groups` |
| Node OIDC example (`oidc/nodejs`) | `http://localhost:6100` | `http://localhost:6100/auth/callback` | `http://localhost:6100/login` | `openid profile email` |
| Login form example (`login-form`, port 8000) | `http://localhost:8000` | Return URL: `http://localhost:8000/auth/callback` (Admin UI: Return URL, custom form) | none | not used |

Show in navbar: on for the samples that have a navbar. Each value is also a commented line in the sample's `.env.example`.

## Directory search and membership

After sign-in, every sample shows a "Search users and groups" box. Type a name to get matches
(autocomplete). Pick a user to see the full user object. Pick a group to see the group, its members,
and whether the signed-in person is a member (isMember, directly or through nesting).

The samples call their own server, which asks <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> with the app's token. Each app needs the
**Search and read users, groups and departments** scope: tick it in the Admin UI (Client Apps, scopes) for every sample.
The routes (same in every language): `/auth/directory/search?kind=users|groups&q=`,
`/auth/directory/users/{id}`, `/auth/directory/groups/{id}`, `/auth/directory/is-member?group=`.
They answer 401 when nobody is signed in.

## Session cookies

Each example keeps its session in its own cookie: `quelldap_py_sid` (Python), `quelldap_node_sid` (Node and the React sample), `quelldap_rust_sid` (Rust). Browsers share cookies across ports on the same host, so two samples with the same cookie name log each other out. If you copy a helper into your own app, give it a name of its own.

The navbar shows the client app names and the user's name only. Groups never show in the navbar.

## Signing in across apps

Each app keeps the person's session on its own server, under its own cookie. Apps never share a cookie, so they can run on any host, domain or port. The shared part is <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s central session. When an app opens with no session, it first asks <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> silently (`prompt=none`). If the central session exists, the person is signed in with no page shown. If not, the app stays signed out and shows Sign in.

**Sign out.** The navbar's Sign out posts to `/auth/sign-out`. That ends this app's session and sends the browser to `/api/sso/apps/{client_id}/logout` on <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> asks the person to confirm with a Sign out button there (a link from another site cannot sign them out), and that button ends the central session. When the central session is gone, an app's silent check ends that app's own session too, so the person is signed out of every app. Each app also checks the central session in a hidden frame (`/auth/check`) on load, when the tab comes back, and every minute. If the central session is gone, the app signs out too. No back-channel or front-channel notice is needed for this. The check needs the central cookie to reach <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> from the app's page. When the hidden frame reports the central session gone, the app asks <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> at the top level once per page load instead, under a spinner, so a plain-HTTP setup (where the cookie does not reach the frame) does not sign people out by mistake. See the cookie note in `references/features.md`.

Signing out ends the session in that app only. The central session stays, so other apps still sign in silently until it expires or the person ends it on the <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> sessions page.

## Which sign-in shares a session

- **<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> sign-in page (SSO, the Sign in button).** The person signs in on <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s own page. If the app
  has signed in through <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s page, every other app also shows the person
  as signed in, including their navbars. Apps without that setting still need their own sign-in.
- **Embedded sign-in form (`<quelldap-login>`).** The form signs the person into *this app only*. The app's
  session stays local; <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> keeps no central session, so other apps' navbars still show **Sign in**.
  Only this app's navbar shows the person as signed in.

Both samples put these two paths side by side on the signed-out page.

## How it works

**`loginStrategy="sso"` (default).** The component sends the browser to `/auth/login?return_to=<this page>`.
The server starts OpenID Connect with PKCE and redirects to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s hosted sign-in page, which
is themed per app. After sign-in the browser comes back to `/auth/callback`. The server exchanges
the code, checks the ID token and keeps the user in its own session. <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> applies the app's
second-factor policy itself on its own page, so your app never redirects to an MFA page.

**`loginStrategy="none"`.** The component renders <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s embedded form (`quelldap-login.js`,
copied from `examples/embedded-login`). The password goes straight to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. The browser then
posts the sealed token to `/auth/login-token`, and the server opens it with the app's login key.
Pass `loginForm="/my-login"` to use your own sign-in page instead; it receives `?return=<this page>`.

**Server-rendered navbar (Python and Rust).** For apps without React, `render_navbar(user, apps, ...)`
(Python: `python/quelldap/navbar.py`, Rust: `rust/src/navbar.rs`) returns the same unstyled navbar as
react-lib's `<Navbar>`, with the same sections and `data-quelldap-*` hooks. Feed it the user from
`/auth/me` and the apps from `/auth/apps`. Text is escaped. The brand is trusted markup.

**My apps.** `GET /auth/apps` returns `{ apps }`, the navbar's list for the signed-in person, from `POST /api/access/apps/user` with the app's token. Signed out: an empty list. Tiles for your own apps need <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> Premium (`custom-login-form-and-navbar`); QuellGather's needs Business.

**The user object** is the same in both strategies: `{ id, name, email, username, groups, permissions, attributes }`. `permissions` lists the values the person holds on the app, e.g. `["VIEW", "EDIT"]`. `/auth/me` returns `{ user, permissions }`, so `RequireGroup` and `RequirePermission` work.
It lives in the server session. The browser holds only the app's HttpOnly cookie, never the user,
a password or a token.

## React

The React components live in `examples/react-lib` (`@pigeonholes/quelldap`): `QuellDAPProvider`, `LoggedInUser`,
`LoginForm`, `RequireGroup`, `RequirePermission`, `LogoutButton` and `useLoggedInUser`. See its README.

## Python (FastAPI)

```python
from fastapi import FastAPI
from quelldap.fastapi import install_loggedin_user

app = FastAPI()
install_loggedin_user(
    app,
    quelldap_url="https://auth.example.com",
    client_id="qdl_...",
    client_secret="qds_...",
    redirect_uri="https://app.example.com/auth/callback",
    login_key_b64u="...",          # only for loginStrategy "none"
)
```

Tests: `pip install -r requirements.txt && pytest -q`. The sample app is `python/app.py` (see the table above).

## Node (Express)

```js
import express from "express";
import cookieParser from "cookie-parser";
import { installLoggedInUser } from "./loggedin-user.mjs";

const app = express();
app.use(express.json(), cookieParser());
installLoggedInUser(app, {
  quelldapUrl: "https://auth.example.com", clientId: "qdl_...", clientSecret: "qds_...",
  redirectUri: "https://app.example.com/auth/callback", loginKey: "...",
});
```

Tests: `npm install && npm test` (Node 22+).

## Rust (axum)

```rust
let app = Router::new().merge(loggedin_user::router(LoggedInUserConfig {
    quelldap_url: "https://auth.example.com".into(),
    client_id: "qdl_...".into(),
    client_secret: "qds_...".into(),
    redirect_uri: "https://app.example.com/auth/callback".into(),
    login_key: Some("...".into()),
}));
```

Tests: `cargo test` in `rust/`. The sample app is `rust/src/main.rs`, which uses `sample_router`.

## Before you go live

- Register the Return URL exactly, and the app's origin for the embedded form (Client apps, Edit, Sign-in).
- Replace the in-memory session maps in the samples with a real session store. The Python package has one:
  `DatabaseSessionStore` (set `SESSION_DATABASE_URL` in the sample).
- Store per-group settings by the group `id` in the user object, not by its name, which can change.
- Set cookies to `Secure` only over HTTPS. The samples assume HTTPS.
- `return_to` must be a path on your own site. The routes refuse anything else.
- The login key and client secret stay on the server.
