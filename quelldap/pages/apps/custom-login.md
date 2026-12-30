# Your own sign-in form

Use this when you want to draw the whole sign-in form yourself, with your own HTML, CSS and JavaScript. If the stock form is enough, use the drop-in `<quelldap-login>` element in `examples/embedded-login` instead.

## How it stays safe

- Your page is served from an origin that you registered for the app (Client apps, Edit, Sign-in). <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> refuses every other origin.
- The page calls <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s JSON endpoints straight from the browser. The username and password go to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> over HTTPS, and your app server never receives them.
- <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> returns a sealed token, which your server opens with the app's login key, as in `examples/login-form`. A token lapses after about 10 seconds, so send it on at once.
- No app secret is used in the browser. There is no server-side password route. Do not add one to your app.

## Files

- `quelldap-auth.js`: a headless helper with no UI. It exports `createQuelldapAuth({ baseUrl, appId })` with `brand()`, `signIn({ state, username, password })` and `stepUp({ state, ticket, code })`, plus `newState()`. Errors throw `QuelldapAuthError` with a `code`, such as `invalid_credentials`, `throttled` or `invalid_code`.
- `index.html`: a complete example form. It styles itself from the app's sign-in page settings, checks the `state` it stored, handles the second factor, and sends the token to your server.

## Steps

1. In <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>, turn on the hosted login form for the app, set its Return URL on the same origin as your page, and register that origin as an embedding origin.
2. Copy `quelldap-auth.js` next to your page. Set `QUELLDAP` and `QUELLDAP_CLIENT_ID` in your page.
3. Create a random `state` for each sign-in, store it, and send it with each request. Compare it again when the token comes back.
4. Call `signIn`. Two-step verification is always required, so the result is `mfa_required`: ask for the code and call `stepUp` with the `ticket`, then send the `token` to your server. A person with no authenticator yet gets the error `mfa_setup_required`; show them `setupUrl`.
5. Show the links <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> gives you (`auth.links(state)`: `setupUrl`, `resetUrl`, `changePasswordUrl`). Do not hard-code them. The reset link opens the <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> page that asks for the code from the authenticator. Local accounts then set a new password; AD accounts go to the password reset address the admin set for their source.
5. Show the error message from `QuelldapAuthError` as it is. It never says whether an account exists.

## Endpoints used

| Call | Body | Result |
| --- | --- | --- |
| `GET /api/embed/apps/{app_id}/brand` | none | `{name, accent, logo, intro, css}` |
| `POST /api/embed/login` | `{appId, state, username, password}` | `{status: "mfa_required", ticket, links}`, or HTTP 409 `{status: "error", error: "mfa_setup_required", setupUrl, links}` when the person has no two-step verification yet |
| `GET /api/embed/apps/{appId}/links?state=` | none (origin-checked) | `{setupUrl, resetUrl, changePasswordUrl}` |
| `POST /api/embed/login/step-up` | `{appId, state, ticket, code}` | `{status: "ok", token}` |
| `POST /api/embed/login` (password must change) | `{appId, state, username, password}` | HTTP 409 `{status: "error", error: "password_change_required", changePasswordUrl}`; the password was right, so send the person to `changePasswordUrl` first |

Every call needs an `Origin` header for a registered origin. Requests from any other origin are refused.

Run the sample: copy `.env.example` to `.env`, fill it in, then `pip install -r requirements.txt` and `python server.py`. It serves the page on http://localhost:7010/ and opens the token <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> returns. Register `http://localhost:7010` as an embedding origin for the app, with the Return URL `http://localhost:7010/auth/callback`. The page posts to `/api/sign-in` on this server, so the Return URL is only used by the stock forms.

## Register app form (Admin UI, Client Apps > Register an app)

The custom sample is a page that collects the password itself and calls <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s JSON endpoints.

| Field | Value |
| --- | --- |
| Name | `Custom login` |
| Allowed to | nothing to tick: every registered app may call the permission endpoints |
| Embedding origins | `http://localhost:7010` (the origin of the page; required) |
| Return URLs | leave empty (not OIDC) |
| Show in navbar | off |
| Login form | **Your own form (app-only session): the app collects the password itself**, with a Return URL on the same origin, e.g. `http://localhost:7010/auth/callback` |
| Return URL | `http://localhost:7010/auth/callback` (must be on an embedding origin) |
| Directory sources this app's users may use | all (default), or choose the sources |

Copy the login key shown once into the server that opens the token. The page itself holds no secret.
