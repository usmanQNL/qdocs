# Endpoints and login form

## Endpoints {#endpoints}
- **Route:** `/endpoints` (the old `/single-sign-on` path redirects here). Menu: Endpoints.
- **Purpose:** The sign-in endpoints for each enabled app: OpenID Connect and SAML 2.0 side by side, one card per app. Apps are registered under Client apps first, where their return URLs, two-step verification and sign-out URLs are set.
- **Licence:** needs the `sso` feature. Without it the page is read-only and a notice says so.
- **Header buttons:** New OIDC key (starts a new OpenID Connect signing key now); New SAML key (starts a new SAML signing key and publishes its certificates).
- **One card per enabled app** (apps without the `oidc` scope show only SAML; with no apps, a hint asks to register one)

### OpenID Connect (left card, per app; needs the `oidc` scope) {#oidc}
  | Field | Editable | Meaning |
  |---|---|---|
  | Scoped URLs for this app (`single-sign-on-scoped-urls`) | Read-only | The app's account, user, membership and logout API paths, for reference. |
  | Save OpenID Connect | Action | Stores the sharing setting. |

  Return URLs, groups, two-step verification and sign-out URLs are not on this page. They are set in the app's form under Client apps (`client-app-section-sign-in`, `client-app-section-sign-in-security`).

### SAML 2.0 (right card, per app) {#saml}
  | Field | Editable | Meaning |
  |---|---|---|
  | Entity ID | Yes | The app's SAML entity identifier (SP entity ID). |
  | Assertion consumer (ACS) URL | Yes | Where the app receives SAML responses. |
  | Save SAML | Action | Stores these settings. Both fields empty turns SAML off for the app. |
  | Give these to the app (`single-sign-on-saml-values`) | Read-only, shown once Entity ID and ACS URL are saved | QuellDAP's metadata URL, sign-in URL and entity ID (issuer), each with a Copy button, and the signing certificate (PEM) with Download and Copy buttons. |

## Login form settings {#login-form-settings}
- **Opened from:** `client-apps` (Login button). Dialog. Login form for one app: users sign in with their own username and password, and QuellDAP returns an encrypted token to the app's Return URL.
- **Licence:** changing settings needs the `sso` feature (Business tier); otherwise read-only.
  | Field | Editable | Meaning |
  |---|---|---|
  | Login form mode (`login-form-mode`) | Yes (radios) | "QuellDAP sign-in page" (QuellDAP shows the sign-in page; may share the central session) or "Your own form (app-only session)" (the app collects the password itself through the embedded form; never shares the central session). Changing to custom turns the central session off. |
  | Return URL | Yes | Where the sealed token is posted. Exact match. HTTPS only, except localhost for development. Empty and saved turns the form off. |
  | Two-step verification for this app | Yes (radios, minutes window, risk checkbox, `login-form-mfa-policy`) | Shown when the shared session is on. Strictly require MFA, or accept the risk with a recorded acknowledgement. The window (1 to 1440 minutes, default 500 for a new app) applies when strict. Who accepted the risk and when are read-only. |
  | All enabled sources (and local users) | Yes (checkbox, default on) | Lets the app's users sign in through every enabled directory source and local users. |
  | Per-source checkboxes | Yes (when "All" is off) | Choose the sources this app's users may use, by source ID (e.g. `ad`, or a custom source ID). A name in two sources must be typed as `DOMAIN\name` or `name@domain`. |
  | Send users here (read-only, both modes) | No | Example link: `/login-form?app_id=<client ID>&state=<random value>`. The app stores `state` in its session and checks it on return. |
  | Login key (shown once) | Read-only, after rotate or save | The key the app uses to open tokens. Shown once with Copy. Tokens sealed with an older key stop opening. |
  | Rotate key | Action (confirmation) | Makes a new login key; the current one stops working at once. Needs the form turned on. |
  | Turn off | Action (confirmation) | Stops sign-in through the form. The key is kept. |
  | Save | Action | Stores the URL and the source choice. |
