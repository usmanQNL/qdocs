# Groups

## Groups {#groups}
- **Route:** `/groups`
- **Purpose:** Every group in one list: security groups and distribution lists synced from your directory sources (AD), and local groups made in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. Nested membership is resolved for both. Local groups show in deep purple.
- **Header:** New group (button) opens `group-new`.
- **Filters** (client-side)
  | Filter | Values | Meaning |
  |---|---|---|
  | Name | Free text | Matches the group label. |
  | Email | Free text | Matches mail. |
  | Type | All, Security groups, Distribution lists, External groups | Group kind, or only the groups marked external. |
  | Origin | All, AD, Local | Where the group comes from. |
- **Grid columns** (read-only; click a row to open details): Sign-in name (a red "No sign-in name" button when the name is missing or clashes), Email, Type (says "external" for marked groups), Origin (AD or Local). Sorting and paging (25 per page).
- **Selection bar:** none.

## Group details {#group-details}
- **Route:** opened from `groups` by clicking a row (side sheet).
- **Header:** name, origin badge, type badge, External badge (marked groups). Subtitle: mail or distinguished name. Warning badge when some members are outside the synced OU paths.
- **Sign-in name** (above the tabs, editable): the name SSO claims and LDAP use for this group, unique across all groups. Shows whether it is the default or set by an admin. Save sets it; Use default clears it. Same rules as a user's sign-in name.
- **Tabs:** Members; Manage (local groups only); Member of (count); All attributes (AD groups only); Custom attributes.
- **Members tab** (`GroupMembers`)
  | Control | Editable | Meaning |
  |---|---|---|
  | Expand nested groups | Yes (toggle, default on) | On: members of child groups are included. Off: direct members only. |
  | Include disabled | Yes (toggle, default off) | Shows disabled users too. |
  | Member count | No | Number of rows shown. |
  Each row: user (name, email, disabled badge) or group (name, type), and "direct" or "via" the chain. Clicking a user opens `user-details`.
- **Manage tab** (local groups only, `ManageLocalGroup`)
  | Field | Editable | Meaning |
  |---|---|---|
  | Member picker | Yes | Search and add users from any source, AD groups or other local groups. |
  | Direct member list | Yes (remove) | Current direct members; Deleted badge marks members removed from AD. Remove (×) takes a member out. |
  | Name | Yes | Required. |
  | sAMAccountName | Yes | Unique across users and groups. Apps that match groups by this name see it. |
  | Type | Yes | Security group or Distribution list. |
  | Email | Yes | Optional address. |
  | Description | Yes | Optional text. |
  | External | Yes (switch) | Its members, also those in groups inside it, are vendors, clients or other outsiders. Apps are told. Not together with Secret. |
  | Secret | Yes (switch) | Hidden from apps and from LDAP. It still grants permissions and sign-in. |
  | Save | Action | Stores the changes. |
  | Delete group | Action (confirmation) | Removes the group; its members are not deleted. |
- **Member of tab:** groups this group is nested in, with source and path.
- **All attributes tab** (AD groups): every directory attribute, read-only.
- **Custom attributes tab:** values of admin-defined group attributes (see `attributes`).

## New group {#group-new}
- **Opened from:** `groups` (New group). Dialog.
- **Fields**
  | Field | Editable | Meaning |
  |---|---|---|
  | Name | Yes | Required. |
  | sAMAccountName | Yes | Optional. Defaults to a form of the name. Must be unique across users and groups. |
  | Email | Yes | Optional. |
  | Description | Yes | Optional. |
  | Type | Yes | Security group (default; used for sign-in claims and access grants) or Distribution list (mail only). |
  | External | Yes (switch) | Its members, also those in groups inside it, are vendors, clients or other outsiders. Apps are told. Not together with Secret. |
  | Secret | Yes (switch) | Hidden from apps and from LDAP. It still grants permissions and sign-in. |
- **Button:** Create group. Opens the new group's details.

## Add members {#member-picker}
On a local group's **Manage** tab, search for users from any source, AD groups or other local groups and add them.
