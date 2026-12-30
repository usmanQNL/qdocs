# Test and check pages

## Check permissions {#check-permissions}
- **Route:** `/permission-check`
- **Purpose:** Shows what a user holds in a client app: their permissions there, whether they can sign in, and an optional value test (for example EDIT). Uses the same rules the app gets from `/api/access/values` and `/api/access/check`. The admin endpoint is `POST /api/permissions/check`.
- **Fields**
  | Field | Editable | Meaning |
  |---|---|---|
  | User | Yes (type to search, click to pick) | Matches name, username, UPN or mail. Clear (×) to change. |
  | Client app | Yes (type to search, click to pick) | Matches app name or client ID. |
  | Permission to test | Yes (optional) | One value, case-insensitive. Shows Allowed or Not granted. |
  | Check permissions | Action | Runs the check. |
- **Result card** (read-only): Can sign in or Cannot sign in with the reason, the permissions held, the groups they come through, and the value test.

## Check membership {#check-membership}
- **Route:** `/membership-check`
- **Purpose:** Answers "is this user in this group?" from the cache, counting nested membership. The page also shows the equivalent API call.
- **Group type tabs:** Security group, Distribution list, Local group. Changing the tab clears the chosen group.
  | Field | Editable | Meaning |
  |---|---|---|
  | User | Yes (type to search, click to pick) | Matches name, username, UPN or mail. Disabled users are included. Clear (×) to change. |
  | Group (label follows the tab) | Yes (type to search, click to pick) | Groups of the chosen kind only. |
  | Check membership | Action | Runs the check. |
- **Result card** (read-only)
  | Item | Meaning |
  |---|---|
  | Member / Not a member | Result. |
  | User, Group, Group type badge | What was checked. |
  | Membership | "direct", or "via" the chain of groups when nested. |
  | API call | The `GET /api/...is-member/...` request the page made, so you can reproduce it from an app. |

## Test email {#test-email}
- **Route:** `/email-test`
- **Purpose:** Send one email now through the saved SMTP server. Needs the `alerts` licence feature.
- **Fields:** To, Subject, Message, Send as (<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> itself, or an app with the email permission; its permission and limit are checked).
- **Result** (`test-email-result`): accepted by the mail server, or a plain explanation and the server's answer (never the password). A test is not listed under Sent email and does not count toward a limit.

## Test sign-in {#test-sign-in}
- **Route:** `/auth-test`
- **Purpose:** Checks a username and password with a live bind against Active Directory. Nothing is stored. The password is encrypted in the browser before it is sent, and cleared after each check.
  | Field | Editable | Meaning |
  |---|---|---|
  | Username | Yes | Username, `DOMAIN\username`, UPN or mail. |
  | Password | Yes | Encrypted in the browser before sending. Cleared after the check. |
  | Check with AD | Action | Runs the check. |
- **Result card** (read-only)
  | Result | Meaning |
  |---|---|
  | Credentials accepted by AD | Password is correct and the account can sign in. |
  | Wrong username or password | Rejected by AD. |
  | Password is right but the account cannot sign in | For example locked, expired, or disabled in AD. |
  | AD returned an error | Connection or server problem; the detail line says more. |
  | User and group list | After a success, the user's UPN and groups with source and membership path. |
