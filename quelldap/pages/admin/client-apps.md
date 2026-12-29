# Client apps

## Client apps {#client-apps}
- **QuellDAP certificate (`client-app-issued-certificate`):** in the app's certificates dialog. Issue (or issue a new one, which replaces the old), Download bundle (one .p12 file with the app's certificate, key and the client CA, with a password shown again here), and Revoke (unpins the certificate from the app). The admin distributes the bundle; QuellDAP does not send it anywhere.
- **Route:** `/clients`
- **Purpose:** Applications allowed to call QuellDAP. Each app gets a client ID and secret for its `.env`, and can be scoped, certified, and given login and attribute settings.
- **Header:** Register app (button) opens the register dialog.
- **Table** (one row per app). Kept short on purpose: everything else is on the Edit form.
  | Column | Editable | Meaning |
  |---|---|---|
  | App | No | Name and optional description. |
  | Client ID | No | Public identifier the app sends. |
  | Scopes | No | What the app may call: badges such as `access`, `ldap`, `sso`. |
  | Enabled | Yes (switch) | Turns the app on or off. A disabled app cannot call QuellDAP. |
  | Look | Opens dialog | Sign-in page look for the app (see `client-app-branding`). |
  | Login | Opens dialog | Login form settings for the app (see `login-form-settings`). |
  | Edit | Opens dialog | Every other setting, including credentials, certificate, disabled users and attributes (see `client-app-edit`). |
  | Delete (trash icon) | Action (confirmation) | Deletes the app. It can no longer call QuellDAP. |


## Register an app and Edit {#client-app-register}
- **Opened from:** `client-apps` (Register app, or Edit on a row). One form for both; Edit saves every setting at once. Register shows the credentials dialog with the secret afterwards.
- **Basics:** Name (required), Description, This app may use (scope checkboxes; at least one). Defaults to `access`.
- **Sign-in and return URLs:** Embedding origins (one per line; gated by `sso` and `custom-login-form-and-navbar`). Return URLs (one per line; shown when OpenID Connect is ticked; gated by `sso`). Return URLs must be on an embedding origin. Below them, when OpenID Connect is ticked, the card "Two-step verification and sign-out" (`client-app-section-sign-in-security`): strict MFA or accept the risk (with a recorded acknowledgement), the MFA window in minutes when strict, and back-channel and front-channel logout URLs (HTTPS, or localhost). The card has no button of its own: its values save with the form's one Save button. Shown after the app is saved. A note explains that single sign-on works through a central QuellDAP session shared by every app that uses it, and that sign-out URLs are optional.
- **Email limit** (`client-app-email-limit`, shown when the `email` scope is ticked): emails this app may send in 24 hours (1 to 100000, default 500). The `email` checkbox needs the `app-email` licence feature; `email-outside` can be ticked only with `email`.
- **Permissions:** Permission sets (checkboxes), groups with their values, user and group attributes to return. Only members of attached groups may sign in.
- **Navbar:** This app is (Our own app, or QuellGather; QuellGather is disabled without `quellgather-support`, and only one app can be it), Show in navbar (switch, needs a launch URL) and Launch URL (must be on an embedding origin, or for QuellGather also on a return URL's site). Show in navbar and Launch URL are gated by `custom-login-form-and-navbar`, or by `quellgather-support` when the app is QuellGather. Gated fields are disabled with a note.
- **Credentials, certificate and users** (`client-app-section-credentials`, Edit only): LDAP bind DN (when the app has one, read-only); Secret (last 4 characters, rotation due or date, previous secrets in the grace period) with Rotate secret and Revoke now (both confirmed); Client certificate summary ("Required", "N registered", "None") with Manage certificates (opens `client-app-certificates`); Disabled users in lists and member lists (Server default, Hide, Include; saved with the form); Last used (read-only); Attributes (opens `client-app-attributes`).
- **Not on this form:** the login form (Login), the sign-in page look (Look), and SAML or MFA settings. Each keeps its own dialog or page.
- **Button:** Register or Save. Cancel closes without saving.

## App credentials {#client-app-credentials}
- **Opened from:** after registering an app, or after rotating a secret.
- **Content**
  | Item | Meaning |
  |---|---|
  | `.env` block | `QUELLDAP_URL`, `QUELLDAP_CLIENT_ID`, `QUELLDAP_CLIENT_SECRET`. Copy button puts it on the clipboard. |
  | LDAP notice (LDAP apps only) | Point the app at QuellDAP on port 636 (LDAPS) as an Active Directory server. Bind DN and password are the secret. LDAP apps cannot rotate on their own, so paste the new secret in during the grace period. |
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

### QuellDAP-issued certificate {#client-app-issued-certificate}
QuellDAP can issue the app a certificate signed by its client CA. Download the `.p12` bundle and give it to the app.

### Sign-in and return URLs {#client-app-section-sign-in}
The addresses the app may be sent back to, and the sites that may show its sign-in form.

### Two-step verification and sign-out {#client-app-section-sign-in-security}
How often this app asks for the code again, and where it is told about sign-out (OpenID Connect).

### Two-step verification for this app {#single-sign-on-mfa-policy}
Everyone uses two-step verification. Here you set how long a code stays good for this app.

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

## Sign-in page look {#client-app-branding}
Sets how the sign-in page looks for this app.

### Look settings {#client-app-branding-form}
Logo, accent colour, intro text and CSS. Plain text and images only.

### Preview {#client-app-branding-preview}
Shows the page as people will see it.

### Name and intro in other languages {#client-app-translations}
Set the keys shown here in a language file (Settings, Languages).

### Sites that may show the sign-in form {#client-app-embed-origins}
One origin per line. Only these pages may show the embedded form for this app.
