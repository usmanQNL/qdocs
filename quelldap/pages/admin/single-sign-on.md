# Endpoints and login form

## Endpoints {#endpoints}
- **Route:** `/endpoints` (the old `/single-sign-on` path redirects here). Menu: Endpoints.
- **Purpose:** <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s own side of single sign-on: the signing keys and the values SAML apps need.
- **Licence:** needs the `sso` feature.
- **Header buttons:** New OIDC key; New SAML key.

## OpenID Connect {#oidc}
Set per app under Client apps, Edit, Sign-in: return URLs, sign-out URLs and the read-only scoped URLs for the app.

## SAML 2.0 {#saml}
Set per app under Client apps, Edit, Sign-in: the app's Entity ID and Assertion consumer (ACS) URL, then Save. Both empty turns SAML off.

**Give these to the app:** the metadata URL, sign-in URL, <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s entity ID and signing certificate. They are on the Endpoints page, and on the app's form once SAML is saved.

## Login form settings {#login-form-settings}
- **Where:** Client apps, Edit, Sign-in. Users sign in with their own username and password, and <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> returns an encrypted token to the app's login form return URL.
- **Licence:** `sso` (Business tier).
  | Field | Meaning |
  |---|---|
  | Login form | "<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> sign-in page" (uses the central session) or "Your own form (app-only session)". |
  | Login form return URL | Where the token is posted. Exact match, on one of the app's sites. HTTPS only, except localhost. Empty turns the form off. |
  | Sources | All enabled sources, or the ones you pick. Local users always can. |
  | Send users here | Example link. The app stores `state` and checks it on return. |
  | Rotate key | New login key at once. It is shown once. |
  | Turn off | Stops sign-in through the form. The key is kept. |
