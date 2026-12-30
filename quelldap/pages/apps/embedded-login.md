# Embedded sign-in form

`quelldap-login.js` defines `<quelldap-login>`, a sign-in form you can drop into your own page. It draws <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s branded form (the app's logo and intro, and the shared accent colour and CSS), and sends the username and password to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> only.

## Set it up

1. In <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>, open Client apps, Edit, Sign-in, add your page's origin and turn on the login form. Set the logo and intro on the General tab, and the shared colour and CSS with the <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> sign-in page button.
2. Add the origin of your page (for example `https://portal.example.com`) as an embedding origin for the app. <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> refuses every other origin. The app's return URLs and Return URL must sit on one of these origins too.
3. Copy `quelldap-login.js` into your site. Add `<quelldap-login src="https://auth.example.com" app-id="qdl_..." state="...">`.
4. Listen for `quelldap-token`. Send the token to your server straight away, and open it there with the app's login key, as in `examples/login-form`. Check the `state` you made and stored.

## Test it locally

Serve this folder on port 7000 (for example `python -m http.server 7000`), then register `http://localhost:7000` as an embedding origin for the app.

## What happens

- The password goes from the browser to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> over HTTPS. Your page never receives it.
- If the app uses the strict second-factor policy, the element asks for the code next (`mfa_required`). Users who have no authenticator yet get `mfa_setup_required`; they must set one up on the hosted sign-in page first. A local account that must change its password (a temporary or expired one) gets HTTP 409 with `error: "password_change_required"` and `changePasswordUrl`, the <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> change-password page. Send the person there (in a new tab or a window), then sign in again once the password is set.
- The token is the same sealed token as the hosted form. It lapses after 10 seconds, so send it on at once.
- Cookies are not used. The embedded form does not share a <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> session with other apps.

## Your own form

If you want to draw the whole form yourself, use `examples/custom-login`. It calls the same endpoints through the headless helper `quelldap-auth.js`, from your own page on a registered origin. The password still goes only from the browser to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>.

## Endpoints (for other clients)

| Call | Purpose |
| --- | --- |
| `GET /api/embed/apps/{app_id}/brand` | Look of the sign-in page. Origin must be registered. |
| `POST /api/embed/login` | `{appId, state, username, password}` gives `{status: "ok", token}` or `{status: "mfa_required", ticket}`. |
| `POST /api/embed/login/step-up` | `{appId, state, ticket, code}` gives `{status: "ok", token}`. |
| `POST /api/embed/login` (password must change) | HTTP 409 `{status: "error", error: "password_change_required", changePasswordUrl}`. The password was right; no token is issued. |

Every call needs an `Origin` header that the app registered. Requests without one are refused.

## Register app form (Admin UI, Client Apps > Register an app)

The embedded sample is a page on your own origin that shows <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s form with `<quelldap-login>`. Set these values:

| Field | Value |
| --- | --- |
| Name | `Embedded login` |
| Allowed to | nothing to tick: every registered app may call the permission endpoints |
| Embedding origins | `http://localhost:7000` (the origin of the page; required) |
| Return URLs | leave empty (not OIDC) |
| Show in navbar | off |
| Login form | on, with loginAccept `http://localhost:7000/auth/callback` on your own origin (needed to create the login key; the page sends the token with JavaScript) |

Copy the login key shown once into `QUELLDAP_LOGIN_KEY` in the server that opens the token (the login-form example server, see its README). Not verified: the exact Return URL for this page; confirm it with a sign-in.
