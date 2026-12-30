# Sign-in and first run

## Sign in {#login}
- **Route:** `/login`
- **Purpose:** Admin sign-in. Uses the admin username and admin key. If MFA is on, a second step asks for a code.
- **Fields**
  | Field | Editable | What it means |
  |---|---|---|
  | Username | Yes | Admin account name. Defaults to `admin`. Trimmed before sending. |
  | Admin key | Yes | The admin API key (masked). The built-in admin uses the server's admin key. Required. |
  | Authentication code | Yes (step 2 only) | 6-digit TOTP from the authenticator app, or a recovery code. Shown after a correct key when MFA is on. Numeric input, one-time-code autofill. |
- **Buttons:** Sign in / Verify (step 2), Back (step 2, returns to key entry and clears the code).
- **Behaviour:** if the server has no admin yet, the page redirects to `setup`. Errors from the server are shown under the form.

## First-run setup {#setup}
- **Route:** `/setup` (reached automatically from `login` when no admin exists)
- **Purpose:** Creates the first admin. The setup code is printed in the server log.
- **Fields**
  | Field | Editable | What it means |
  |---|---|---|
  | Admin username | Yes | Name of the first admin. Defaults to `admin`. |
  | Setup code | Yes | One-time code from the server log (the line starting "First-run setup"). Required. |
- **After creation:** shows the username and the admin key once. The key cannot be recovered, so the page asks the admin to save it now. Continue goes to `login`.

## Change password, public {#change-password}
- **Route:** `/change-password` (public, no sign-in)
- **Purpose:** People with a <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> account set a new password: first sign-in, after an admin reset, or when it has expired.
- **Fields**
  | Field | Editable | What it means |
  |---|---|---|
  | Username or email | Yes | Account name or email. |
  | Current or temporary password | Yes | The password now in use (a temporary one after a reset). Sent encrypted (JWE). |
  | New password | Yes | Must meet the local password policy (minimum length, complexity, no reuse of recent passwords). |
  | New password again | Yes | Must match New password. |
- **Button:** Change password. On success the page shows a confirmation; sign in to apps with the new password.
- **Links:** "See your account and groups" goes to `account`.

## Your account, public {#account}
- **Signed-in sessions card (`account-sessions`):** lists the person's shared <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> sign-in sessions (signed in, last active, expires), marks this device, and offers End per other session and Sign out everywhere. Uses the central session cookie, so it shows only the signed-in person's sessions. Read-only fields: signed-in, last-active and expiry times. Actions: End, Sign out everywhere (both confirmed first).
- **Route:** `/account` (public). Sign-in for this page uses the person's own password; no session is kept.
- **Purpose:** A person sees their own details, groups, and password status, and changes their password (<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> accounts only).
- **Sign-in form** (before the profile loads)
  | Field | Editable | What it means |
  |---|---|---|
  | Username or email | Yes | Account to show. |
  | Password | Yes | The person's current password. Checked on every request. |
- **Details card** (read-only): Name, Username, Email, Department, Title. Badge shows "<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> account" or "Active Directory account".
- **First-login notice** (<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> accounts, MFA not yet set up): red alert telling the person to set up an authenticator app now, because Forgot password needs one. Button "Set up authenticator" opens the setup ticket page; "Open the setup page" is a fallback link.
- **Two-step verification card** (`SelfMfaCard`): see the MFA section below.
- **Groups card** (read-only): every group the person is in, including nested ones. Each row shows Name, "direct" or "via another group", and the source (AD or Local).
- **Password card** (read-only status, editable for <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> accounts)
  | Field | Editable | What it means |
  |---|---|---|
  | Last changed | No | Date the password was last set. |
  | Expires | No | Expiry date if the policy sets one; otherwise not shown. |
  | Policy text | No | Minimum length, complexity (three of upper, lower, digit, symbol), and how many previous passwords cannot be reused. |
  | Current password, New password, New password again | Yes | Change form. Only shown for <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> accounts. AD accounts see "Change it there" instead. |
- **Buttons:** Show my account (sign-in), Change password, Done (clears the page, no session is kept).
- **Note:** after a successful password change the old password no longer works here; the page asks for the new one.

## Another admin is signed in {#login-takeover}
Only one admin is signed in at a time. You see who it is and can log them out after confirming. They are told who signed them out, and it is written to the activity log.

## Admin UI on or listener only {#ui-mode-switch}
The switch in the left menu turns the Admin UI off on this UI server. The LDAP listener, sign-in and app sign-in keep working.

## Listener-only page {#listener-only}
Shown while the Admin UI is off on this server. Use the switch to turn it back on.

## Profile {#profile}
People see their profile at `/profile`. Local users can edit their name, email, department, title, phone, mobile and photo.
Directory users see theirs read-only. Custom attributes marked as editable can be changed by the person.

## Signed-in sessions {#account-sessions}
On the account page: the person's sign-in sessions, with **End** for one and **Sign out everywhere**.

## Language {#account-language}
On the account page, people choose the language for their sign-in pages.
