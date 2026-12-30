# Admins, setup tokens and two-step verification

## Setup tokens {#setup-tokens}
- **Route:** `/setup-tokens`
- **Purpose:** Limited, expiring keys for setup tools such as the <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> MCP server. A token can register and edit apps, access sets and local groups; it never deletes and never reaches admin accounts, settings or other tokens.
- **Header:** New token (full-access admins only).
- **Table:** Name (with last 4 characters), Access (Read only / Set up apps), State (active, expired, revoked), Expires, Last used, Created by, Revoke (outline button, confirmation).
- **New token** (`setup-token-add`): Name, Access, Days until it expires (1 to 90). The token is shown once (`setup-token-key`).
- **Revoke** (`setup-token-revoke`): confirmation; the token stops working at once.

## Admins {#admins}
- **Route:** `/admins`
- **Purpose:** Named admin accounts. Full access can change anything; read-only can look but not change.
- **Header:** Add admin (button; only for full-access admins; disabled for a second admin without the `admin-roles` feature).
- **Table** (one row per admin)
  | Column | Editable | Meaning |
  |---|---|---|
  | Username | No | Admin login name. "(you)" marks your own account. |
  | Role | Yes for full-access admins (select) | Full access or Read-only. Read-only admins see a badge instead. |
  | MFA | No | On or Off: whether two-step sign-in is set up for that admin. |
  | Created | No | Date the account was created. |
  | Reset key | Action (not for the built-in key) | Makes a new key; the old one and its sessions stop working. The new key is shown once. |
  | Turn off MFA | Action (confirmation) | Clears the admin's authenticator and recovery codes. For an admin who has lost both. |
  | Delete | Action (confirmation; not your own account) | Removes the admin and ends its sessions. |

## Add admin {#admin-add}
- **Opened from:** Add admin. Dialog.
  | Field | Editable | Meaning |
  |---|---|---|
  | Username | Yes (required) | New admin login name. |
  | Role | Yes (select) | Read-only (default) or Full access. |
- **Note:** a key is shown on the next screen; each admin sets up its own MFA after signing in.
- **Button:** Create admin.

## Admin key {#admin-key}
- **Opened from:** Add admin or Reset key. Dialog.
- **Content:** the new key, shown once, with a Copy button. <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> keeps only a hash.

## Two-step verification, own account {#self-mfa}
- **Where:** Your account page (`account`), card "Two-step verification". Used for password reset yourself: it is not asked at sign-in to apps.
  | Item | Editable | Meaning |
  |---|---|---|
  | Status text | No | Off, or On since <date> with recovery codes left. |
  | Turn on | Action | Shows a QR code and a text key to add to an authenticator app. |
  | Code from the app | Yes | Confirms set-up. |
  | Confirm and turn on | Action | Enables it and shows recovery codes once. |
  | Current code or a recovery code | Yes | Needed for New recovery codes and Turn off. |
  | New recovery codes | Action | Replaces the codes. |
  | Turn off | Action (confirmation) | Turns it off; self-service reset stops working. |
- **Note:** each step re-checks the password on the account page.

## Two-step verification, admin control {#user-mfa}
- **Where:** `user-details` overview, above the stored-password row.
  | Item | Editable | Meaning |
  |---|---|---|
  | Status text | No | On (with recovery codes left) or off. |
  | Turn off | Action (confirmation) | For a person who lost their authenticator and whose identity has been confirmed. They can set it up again. |

## Confirm an admin change {#admin-confirm}
Deleting or changing an admin asks you to confirm.

## New setup token {#setup-token-add}
Give the token a name, an access level (read only, or set up apps) and a life of 1 to 90 days.

## Copy the token {#setup-token-key}
The token is shown once. Copy it into your tool's settings.

## Revoke a token {#setup-token-revoke}
Revoking stops the token at once.
