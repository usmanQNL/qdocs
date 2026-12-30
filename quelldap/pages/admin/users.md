# Users

## Users {#users}
- **Departments filter** (`users-departments`): full-width multi-select under the filter dropdowns. Type to search departments (`GET /api/departments`, each option shows its enabled user count); click one to add it as a pill, and click its × to remove it. The table shows users in any selected department.
- **Route:** `/users`
- **Purpose:** Every account in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>, from AD and created here. Filter, select, act in bulk, and open details.
- **Header:** New user (button) opens the new-user dialog.
- **Filters** (all client-side, not saved)
  | Filter | Values | Meaning |
  |---|---|---|
  | Name | Free text | Matches display name or sAMAccountName. |
  | Email | Free text | Matches mail. |
  | Status | All, Enabled, Account ended, Disabled (locally), Disabled in AD | Account ended is past its end date. Disabled (locally) is a Disable made in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>: Enable undoes it, and only that. Disabled in AD is set in AD: only a sync can re-enable it. |
  | Stored AD password | All, Valid, Expired, Needs refresh, None | Whether <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> holds an AD password for sign-in. See `user-details` for meaning. |
  | Last signed in | All, Recorded, Not recorded | Whether a sign-in has been recorded. "Not recorded" is not the same as "never signed in". |
  | External | All, External people, Not external | Vendors, clients and other outsiders: people who are or were in an external group. |
  | Source | All, From AD, Local | Where the account lives. |
  | Department | Set from the Departments filter | Users in any selected department. Remove a pill to drop it. |
- **Grid columns** (read-only; click a row to open details): checkbox (selection for bulk actions), Name, Username, Sign-in name (shows "Clash: set a sign-in name" when empty), Email, Source (AD or Local), Status (Enabled or Disabled), External, Stored AD password, Last signed in. Sorting and paging (25 per page) are on.
- **Selection bar:** Select visible, Clear, and bulk action buttons: Enable, Disable, Remove external mark, Remove stored password, Import to local (only when the import-to-local feature is licensed), Delete (destructive).
- **Bulk action dialogs:** each action asks for confirmation and states how many of the selected users will change. Users who do not qualify are skipped and listed in the results dialog (e.g. "Already disabled").
- **Action meaning**
  | Action | Meaning |
  |---|---|
  | Enable | Lets a disabled user sign in again and appear in the API and LDAP listener. |
  | Disable | Hides the user from the API and LDAP listener, blocks sign-in, removes access and group membership here. AD is not changed. |
  | Remove external mark | Apps treat the person as staff from then on. People who are still in an external group are skipped. |
  | Remove stored password | Forgets the AD password <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> kept. Next sign-in goes to AD. |
  | Import to local | Turns an AD account into a <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> account and keeps its last AD password. AD is no longer used to check sign-in. |
  | Delete | Removes group memberships. <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> accounts are deleted permanently. AD accounts leave <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> and return at the next full sync if still in AD. |

## User details {#user-details}
- **Route:** opened from `users` by clicking a row (side sheet).
- **Header:** name, source badge (AD or Local), badges for Disabled locally (or Disabled in AD), Locked (local) or Locked out in AD, Account ended (past its end date) and External. Subtitle: distinguished name.
- **Tabs:** Overview; Edit and Password (local accounts only); Member of (count); All attributes; Custom attributes.
- **Overview** (read-only)
  | Field | Meaning |
  |---|---|
  | Status | Enabled or Disabled badge. |
  | sAMAccountName | Logon name, up to 20 characters. |
  | Sign-in name | Editable. The name this user signs in with, unique across all sources, shown with whether it is the default or set by an admin. Empty means a clash with another user or group. Save sets it; Use default clears it. Letters, digits and dots; `_` or `-` singly between them; at most one backslash. |
  | UPN | User principal name. Not a sign-in name. |
  | Mail | Email address. |
  | Title, Department | Job title and department. |
  | Account ends | When the account stops working, or Never. For AD accounts it is the date AD has. |
  | objectGUID | Stable unique ID, used by apps and sync. |
  | objectSid | Security identifier. |
  | Changed / Changed in AD | Last change time. |
  | Cached at | AD accounts only: when the cache last read this account. |
- **External row** (`user-details-external`, external people only): says whether they are in an external group now. Remove mark, after a confirmation, makes apps treat them as staff. It is offered only once they are in no external group.
- **Stored AD password row** (AD accounts): shows whether a password is kept, when it was kept, and its status (valid, expired past the lifetime, needs refresh after the AD password changed, or none). Remove button forgets it.
- **Two-step verification (admin)** (`AdminMfaControl`): see the MFA section.
- **Member of tab:** groups the user belongs to, with source, kind (security, distribution, local), and how it was reached ("direct" or "via" the group chain).
- **All attributes tab:** every directory attribute as read from AD or stored locally. Filter box narrows the list by attribute name. Read-only.
- **Custom attributes tab:** values for admin-defined user attributes. Editable here (see `attributes`).
- **Edit tab (local users)** (`local-user-edit`): names, username, email, job title, department, phone, mobile, last day, manager, the read-only list of direct reports (`local-user-reports`), Save, and Delete user (confirmation).
- **Password tab (local users)** (`LocalPasswordActions`)
  | Item | Editable | Meaning |
  |---|---|---|
  | Status badges | No | Locked (until time, or Locked by an admin), Must change at next sign-in, or Set. |
  | Last changed, Expires, Last sign-in, Failed attempts | No | Password history and lockout counters. Expires shows Never when the policy has no expiry. |
  | Reset password | Action | Sets a new temporary password, shown once, and requires a change at next sign-in. The old password stops working. |
  | Unlock / Lock | Action | Unlock clears a lockout. Lock blocks sign-in until an admin unlocks it. |

## New user {#new-user}
- **Opened from:** `users` (New user button). Dialog.
- **Fields**
  | Field | Editable | Meaning |
  |---|---|---|
  | First name, Last name | Yes | Given name and surname. |
  | Username | Yes | sAMAccountName, required, up to 20 characters. |
  | Email | Yes | Mail address. |
  | Job title, Department | Yes | Optional directory attributes. |
  | Last day | Yes | Optional. The account works through this day, in the server's time zone. Also on a local user's Edit tab, where clearing it removes the end date. |
  | Password | Yes | Optional. Empty means a temporary password is generated and shown once. |
  | Must choose a new password at first sign-in | Yes | On by default. |
- **Read-only info:** the container where the user is created (users container) and the sign-in name `username@<upn suffix>`.
- **Button:** Create user. A temporary password, when generated, is shown once with a copy button.

## Departments filter {#users-departments}
Pick one or more departments under the filters. The table shows users in any of them.

## Bulk actions {#bulk-confirm}
Select users, then pick an action. A dialog says how many of them will change before anything happens.

## Bulk results {#bulk-outcome}
After a bulk action, lists each user's result, with the reason for any that were skipped.

## Confirmations {#confirm-dialog}
Every delete, and other actions that need care, ask you to confirm first.

## Temporary password {#temporary-password}
Shown once after you create a local user or reset a password. Copy it then. The person must change it at first sign-in if that option is on.

## Photo {#local-photo}
Set or remove a JPEG photo (100 KB at most) for a user or local group. A photo you set for a directory user is kept in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> only.

## Edit a local user {#local-user-edit}
On the **Edit** tab of a local user: names, email, title, department, phone, mobile, last day and manager, then **Save**.

## Direct reports {#local-user-reports}
A read-only list, on a local user's details, of the people who report to them.
