# Hosted login form: samples

A client app that cannot speak OIDC or SAML can still sign users in through <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s
login form. This is a Business tier feature (the `sso` license feature).

> **Shared sign-in and second factor:** a login-form app can turn on the central <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> session and a
> per-app MFA policy in the Admin UI, the same as OIDC apps. A second-factor step appears on <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s
> page, and the token gets `"amr"` (`["pwd"]` or `["pwd","otp"]`). Sign-out notices are OIDC-only for now.

## How it works

1. An admin registers the app in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>, sets its **Return URL** (the exact URL that
   will receive the token), and optionally limits which directory sources its users may sign
   in through. The first time the form is turned on, <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> shows the app's **login key** once.
2. The app sends the person to `https://<quelldap>/login-form?app_id=<client ID>&state=<state>`.
   The `state` is a random value of 32 bytes (at least 16 characters) that the app keeps in the
   user's session.
3. The person signs in with their normal username and password.
4. <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> seals the person's record for this app into a token and returns an auto-submitting
   POST form to the Return URL. The form fields are `token` and `state`.

   Note: this is a POST with the token, not the GET with a `code` that the OIDC samples' `/auth/callback` receives. Both use the same path name in their own examples, so do not run both in one app.
5. The app checks the token and uses the record.

## Three different values

Do not mix these up. Only the first two are credentials you store.

| Value | Prefix | What it is | Where it goes |
| --- | --- | --- | --- |
| Client ID | `qdl_` | Names the app. Public. | `QUELLDAP_CLIENT_ID` |
| Client secret | `qds_` | Proves the app's identity to the API. Keep it private. | Used with the client ID to call `/api/oauth/token`. Not used by this login form. |
| Login key | none (43 base64url characters) | The AES-256 key that opens login tokens. Shown once. | `QUELLDAP_LOGIN_KEY` |
| Login token | `qdl1.` | One sealed sign-in result, posted to your Return URL. Not a secret, and it expires in 10 seconds. | Read from the form field `token` and opened with the login key. |

So `qdl1.` is never a client secret: the secret starts with `qds_`, and a token begins with `qdl1.` only because it is the login token format.

## The token

`qdl1.` followed by base64url(`nonce` (12 bytes) || AES-256-GCM ciphertext || tag (16 bytes)).

* The key is the app's 32-byte login key (base64url, 43 characters).
* The additional authenticated data is the app's client ID. A token made for one app does
  not open for another, even with the same key.
* The plaintext is JSON:

```json
{
  "v": 1,
  "aud": "qdl_...",          // the app's client ID
  "iat": 1763283600,        // issued at, seconds since the epoch
  "jti": "uuid",            // unique per token
  "state": "...",           // the state the app sent
  "user": {
    "guid": "...", "sAMAccountName": "...", "userPrincipalName": "...", "mail": "...",
    "displayName": "...", "givenName": "...", "sn": "...",
    "source": "ad" | "local" | "<source id>",
    "attributes": { "costCentre": "CC-42" }  // only attributes marked for exposure
  },
  "groups": ["..."],                          // the groups this app may see
  "access": { "reports": "VIEW EDIT" }       // permissions on this app's linked assets only
}
```

Every token uses a fresh random nonce and a fresh `jti`, so two logins by the same person
produce different tokens.

## What the app must check

* **Decrypt** with its login key and the client ID as AAD. A failure means the token was
  changed, sealed with another key, or made for another app.
* **`state`** matches the value saved in the user's session. This blocks forged logins.
* **`aud`** equals the app's client ID.
* **`iat`** is no more than **10 seconds** old. Keep the app's clock and <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s clock in
  sync (NTP). Otherwise valid logins are refused.
* **`jti`** has not been seen before. The samples remember IDs for 20 seconds. Apps that
  do not want this may skip it, but a token can then be replayed within the 10-second window.

Rotating the login key stops every token sealed with the old key from opening. Do this as soon
as the key may have leaked.

## Password reset

When an admin sets a **reset message** for a directory source, users of that source see it on
the form after a failed sign-in, instead of a self-service reset. Messages allow links, bold text
and line breaks only. Other HTML is removed.

**Forgot password?** is shown only for a local account that has a stored password and two-step
verification on. The person enters their username and a current authenticator (or recovery) code,
then picks a new password. The new password follows the local password rules. The reset never writes
to a directory, so AD accounts never get the link and see the admin's message instead.

## Samples

| Folder | What it shows |
| --- | --- |
| `python/` | `quelldap_login.py`, a verifier with only `cryptography`, plus a standard library server (`app.py`). |
| `nodejs/` | `quelldap-login.js`, a verifier with only Node's `crypto`, plus a small server (`server.js`). |
| `rust/` | A verifier crate (`aes-gcm`, `base64`, `serde_json`). Run it as a command to check a token by hand. |
| `vanilla-js/` | A browser page with no framework. The browser never sees the key: `server.js` makes the state (in an HTTP-only cookie), starts the flow and opens the token. |

Each sample runs against a token from the real backend (the samples were checked with a token
sealed by <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s code, and each one refused replays and tokens for other apps).

The vanilla JS server sets its state cookie with `SameSite=None; Secure`, because the token comes
back in a cross-site POST from <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. That needs HTTPS (localhost also works in current browsers).
The samples keep state in memory. In a real app, keep it in the user's session.

Running a sample: each Python, Node.js and vanilla JS folder has a `.env.example`. Copy it to
`.env`, fill in the three values, and run it. The `.env` file is ignored by git.

```
# Python (3.11 or newer)
cd python && cp .env.example .env && pip install -r requirements.txt && python app.py

# Node.js 22 or newer (no extra packages)
cd nodejs && cp .env.example .env && node server.js

# Vanilla JS, Node.js 22 or newer
cd vanilla-js && cp .env.example .env && node server.js

# Rust: no .env. Pass the values as arguments.
cd rust && cargo run -- <app_id> <login_key> <token> <state>
```


The app's redirect URL in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> must match the sample's return path exactly
(`http://localhost:8000/auth/callback` for local tests; use `http://localhost` only for development).

Ports: the Node server on 8000, Python on 8001, the vanilla JS server on 8003. The Rust example has no server; it is a verifier you call from your own app (reserved: 8002).

## Run the samples

Each sample has a `run.bat` (Windows) and `run.sh` (Mac, Linux). The first run creates `.env` from `.env.example` and stops, so you can fill in
`QUELLDAP_CLIENT_ID` and `QUELLDAP_LOGIN_KEY`. After that the script installs what is missing and starts the sample.

| Sample | Port | Run |
| --- | --- | --- |
| Node (`nodejs`) | 8000 | `run.bat` or `./run.sh` |
| Python (`python`) | 8001 | `run.bat` or `./run.sh` (`-r python` if your command is not `py`) |
| vanilla JS (`vanilla-js`) | 8003 | `run.bat` or `./run.sh` |
| Rust (`rust`) | none (verifier) | `run.bat <token> <state>` or `./run.sh <token> <state>`: checks a login token from a sign-in |

The Rust sample has no server. It checks one login token, which lapses after 10 seconds, so run it right after the sign-in.

## Register app form (Admin UI, Client Apps > Register an app)

The login form example is a **<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> sign-in page**: <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> shows its own form and posts the token to your Return URL.

| Field | Value |
| --- | --- |
| Name | `Login form (Node)`, `Login form (Python)` or `Login form (vanilla JS)` |
| Allowed to | nothing to tick: every registered app may call the permission endpoints |
| Embedding origins | leave empty |
| Return URLs | leave empty (not OIDC) |
| Show in navbar | off |
| Login form | **<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> sign-in page** |
| Return URL | Node `http://localhost:8000/auth/callback`; Python `http://localhost:8001/auth/callback`; vanilla JS `http://localhost:8003/auth/callback` |
| Directory sources this app's users may use | all (default), or choose the sources |

Turning on the form shows the **login key** once. Copy it into `QUELLDAP_LOGIN_KEY` in `.env`.
Then copy the client ID into `QUELLDAP_CLIENT_ID`.
