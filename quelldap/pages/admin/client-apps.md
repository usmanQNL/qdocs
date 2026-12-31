# Client apps

## Client apps {#client-apps}
- **<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> certificate (`client-app-issued-certificate`):** in the app's certificates dialog. Issue (or issue a new one, which replaces the old), Download bundle (one .p12 file with the app's certificate, key and the client CA, with a password shown again here), and Revoke (unpins the certificate from the app). The admin distributes the bundle; <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> does not send it anywhere.
- **Route:** `/clients`
- **Purpose:** Applications allowed to call <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. Each app gets a client ID and secret for its `.env`, and can be scoped, certified, and given login and attribute settings.
- **Header:** [<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> sign-in page](#sign-in-page) sets the look shared by every app. Register app opens the register dialog.
- **Table** (one row per app). Kept short on purpose: everything else is on the Edit form.
  | Column | Editable | Meaning |
  |---|---|---|
  | App | No | Name and optional description. |
  | Client ID | No | Public identifier the app sends. |
  | Scopes | No | What the app may call: badges such as `access`, `ldap`, `sso`. |
  | Enabled | Yes (switch) | Turns the app on or off. A disabled app cannot call <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. |
  | Edit | Opens dialog | Every setting of the app, in three tabs: General, Sign-in, Permissions and API. |
  | Delete (trash icon) | Action (confirmation) | Deletes the app. It can no longer call <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. The confirmation offers two choices: delete the app and keep its teams (they stay for admins to run, the default), or delete the app and its teams. |


## Register an app and Edit {#client-app-register}
- **Opened from:** `client-apps` (Register app, or Edit on a row). One form for both, in three tabs. One Save button saves every tab.
- **General:** name and description; the app's logo and intro text on the sign-in pages; navbar tile; secret, certificate and attributes.
- **Sign-in:** sites that may show the sign-in form, two-step verification time, the login form, OpenID Connect and SAML 2.0.
- **Permissions and API:** what the app may use, the API it can call, email limit, team limit (`client-app-team-limit`, with the `teams` scope), disabled users, permission sets, groups and attributes. The `teams` scope lets the app create its own teams (Premium); see [Teams](teams.md).
- **Button:** Register or Save. Cancel closes without saving. Rotate key, Turn off, the secret buttons and Permissions act at once.

## App credentials {#client-app-credentials}
- **Opened from:** after registering an app, or after rotating a secret.
- **Content**
  | Item | Meaning |
  |---|---|
  | `.env` block | `QUELLDAP_URL`, `QUELLDAP_CLIENT_ID`, `QUELLDAP_CLIENT_SECRET`. Copy button puts it on the clipboard. |
  | LDAP notice (LDAP apps only) | Point the app at <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> on port 636 (LDAPS) as an Active Directory server. Bind DN and password are the secret. LDAP apps cannot rotate on their own, so paste the new secret in during the grace period. |
  | Rotation notice | The client library rotates the secret on schedule. Previous secrets work for the grace period. |
- **Note:** the secret is not shown again.

## App certificates {#client-app-certificates}
- **Opened from:** the Certificate cell of a row.
- **Require a client certificate** (switch): when on, the app's secret and tokens work only over TLS with one of its registered certificates. Needs at least one certificate and the client-certs licence feature. Turning it on ends the app's current tokens.
- **Certificate list** (read-only per entry): subject, issuer, expiry, and SHA-256 fingerprint. Remove (×) deletes the certificate; tokens issued over it stop working (confirmation).
- **Add a certificate**
  | Field | Editable | Meaning |
  |---|---|---|
  | PEM text box | Yes | Public certificate only, starting with `-----BEGIN CERTIFICATE-----`. Never paste a private key. |
  | File picker | Yes | Loads a `.crt`, `.pem` or `.cer` file into the text box. |
  | Add certificate | Action | Needs the client-certs licence feature. |

## Sections of the app form

### Basics {#client-app-section-basics}
Name, description and what the app is allowed to do (its scopes).

### Credentials, certificate and users {#client-app-section-credentials}
The client ID, the secret and its rotation date, the client certificate and which users the app sees.

### Secret {#client-app-secret}
Shows the last characters of the secret and when to rotate it. The full secret is shown only when it is created.

### Certificate summary {#client-app-certificate-summary}
Whether a client certificate is required and how many are registered. Needs the Enterprise tier.

### <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>-issued certificate {#client-app-issued-certificate}
<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> can issue the app a certificate signed by its client CA. Download the `.p12` bundle and give it to the app.

### Sites that may show the sign-in form {#client-app-section-sign-in}
One origin per line, on the Sign-in tab. Only these pages may show the embedded form for this app.

### Two-step verification and sign-out {#client-app-section-sign-in-security}
How often this app asks for the code again, and where it is told about sign-out (OpenID Connect).

### Two-step verification for this app {#single-sign-on-mfa-policy}
Everyone uses two-step verification. Here you set how long a code stays good for this app.

### What the app may use {#client-app-section-permissions}
The first part of the Permissions and API tab.

### Permissions {#client-app-section-access}
The permission sets on the app, the groups that may sign in and what each group may do.

### Permissions and attributes {#client-app-access}
Attach [permission sets](permission-sets.md) and groups, and pick the user and group attributes the app receives.

### Attributes {#client-app-attributes}
Pick which user and group attributes the app receives.

### Navbar {#client-app-section-navbar}
Whether the app has a tile in the navbar, and its launch address.

### Daily email limit {#client-app-email-limit}
Shown when the email scope is ticked: the most messages the app may send in a day.

### Team limit {#client-app-team-limit}
Shown when the teams scope is ticked: the most teams this app may hold (1 to 100000, default 100). Ended teams count until an admin deletes them. Lowering the limit does not remove existing teams; it only stops new ones.

## <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> sign-in page {#sign-in-page}
One look for every client app, opened with the **<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> sign-in page** button above the app list. Every page ends with "Powered by <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>".

### Accent colour {#sign-in-page-accent}
The colour of the sign-in button. Needs the `sso` feature.

### Logo {#sign-in-page-logo}
Shown for apps without their own logo. PNG, JPEG or WebP, at most 200 KB. Needs the `sso` feature.

### Heading and message {#sign-in-page-heading}
Text above the login form. `{app}` in the heading is the app's name. Plain text only.

### Message {#sign-in-page-message}
An optional line above the login form.

### Custom CSS {#sign-in-page-css}
Plain CSS for the sign-in pages. Nothing that loads files or runs code.

### Preview {#sign-in-page-preview}
Shows the colour, logo, heading and message before you save.

## Logo and intro text {#client-app-branding}
On the General tab: the app's own logo and intro text, so people can see which app they are signing in to. Needs the `sso` feature.

### Name and intro in other languages {#client-app-translations}
Set the keys shown here in a language file (Settings, Languages).

## Login key {#client-app-login-key}
Shown once when a login form is turned on or its key is rotated. Copy it into the app.
