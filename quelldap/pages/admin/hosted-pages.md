# Pages your users see

These pages are plain HTML served by the backend, not the Admin UI. They have no sidebar.

## Hosted sign-in {#hosted-login-sign-in}
- **Route:** `GET/POST /login-form?app_id=<client ID>&state=<value>`
- **Purpose:** The sign-in form an app sends people to. The token is posted back to the app's Return URL.
  | Field | Editable | Meaning |
  |---|---|---|
  | Username | Yes | Account name, or DOMAIN\name / name@domain when the name is in two sources. |
  | Password | Yes | Password for the account. |
  | Sign in | Action | Checks the password; a person without two-step verification is sent to `mfa-setup`, otherwise the code is asked and then a sealed token goes to the app. |
  | Forgot password link | Action | Opens `hosted-login-forgot`. Shows the source's reset message instead when one is set. |
- **Hidden fields:** app_id and state (the app's own value, checked on return).

## Hosted reset: code check {#hosted-login-forgot}
- **Route:** `GET/POST /login-form/forgot`
  | Field | Editable | Meaning |
  |---|---|---|
  | Username | Yes | Account to reset. |
  | Authenticator code | Yes | Current six-digit code from the person's authenticator app. Needed because password reset uses two-step verification. |
  | Continue | Action | When the code is right: local accounts open `hosted-login-new-password`; AD accounts are redirected to the password reset address set on their source (or shown its reset message). Refused during the cooling-off period after turning two-step verification on. |

## Hosted reset: new password {#hosted-login-new-password}
- **Route:** `POST /login-form/reset`
  | Field | Editable | Meaning |
  |---|---|---|
  | New password | Yes | Must meet the password policy. |
  | Repeat new password | Yes | Must match. |
  | Save password | Action | Sets the password, then returns to sign-in. |

## Set up two-step verification: start {#mfa-setup-start}
- **Route:** `GET/POST /mfa-setup/start` (public; sign-in sends people here, custom forms link to it)
- **Shown when:** a person signs in without two-step verification, or opens the link from a custom sign-in form.
  | Field | Editable | Meaning |
  |---|---|---|
  | Username | Yes | The account to set up. |
  | Password | Yes | Checked first, with the same throttling as sign-in and a per-address limit. |
  | Continue | Action | Opens `mfa-setup`. Refused from networks outside the allowlist, when one is set. |

## Authenticator setup {#mfa-setup}
- **Route:** `GET/POST /mfa-setup` (ticket-based; reached from `mfa-setup-start`, or from sign-in when two-step verification is missing)
  | Item | Editable | Meaning |
  |---|---|---|
  | QR code | No | Scan with an authenticator app. |
  | Key | No | Text key for manual entry. |
  | Code from the app | Yes | Six-digit code that confirms the set-up. |
  | Confirm | Action | Turns two-step verification on and shows recovery codes. |

## Recovery codes {#mfa-recovery-codes}
- **Route:** shown after `mfa-setup` is confirmed.
  | Item | Meaning |
  |---|---|
  | Recovery codes | Each works once in place of an authenticator code. Shown once only. |

## Messages and return pages {#hosted-login-message}
- **`hosted-login-message`:** a plain message page for errors and notices (title and message text).
- **`hosted-login-return`:** an automatic page that posts the token and state back to the app's Return URL. A Continue button appears only without scripts.

## Sign in with OpenID Connect {#oidc-sign-in}
- **Route:** `GET/POST /api/oidc/authorize` (the login step of OIDC)
- **Purpose:** The sign-in page for an OpenID Connect app. Same fields as `hosted-login-sign-in`: Username, Password, Sign in. Shows an error message when the request is invalid.
