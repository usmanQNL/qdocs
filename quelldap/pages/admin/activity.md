# Logs, email and notifications

## Sent email {#email-log}
- **Route:** `/email-log`
- **Purpose:** Email that client apps sent through <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> in the last 90 days. The message text is never shown.
- **Header:** Status filter (All, Waiting, Sent, Failed).
- **Table:** When, App, To, Subject, Status (with the last error). Read-only; refreshes every 30 seconds.

## Logs {#logs}
- **Route:** `/logs`
- **Purpose:** Syncs, source changes and other activity, newest first. Refreshes every 30 seconds. Shows the latest 1000 entries.
- **Header:** Refresh (reloads the entries and the user list now). Clear all logs (confirmation; deletes every entry for all users and dates, whatever the filters show, then writes one entry recording who cleared it; disabled when the log is empty).
- **Filters** (client-side)
  | Filter | Values | Meaning |
  |---|---|---|
  | User | All users, or one actor | Who did the action, or System. The list comes from the whole log. |
  | From date / To date | Date pickers | Local calendar day range. |
  | Search | Free text | Matches level, area, source, user or message. |
- **Grid columns** (read-only): When (local time), Level (INFO, WARN, ERROR, etc.), Area (e.g. sync, source, auth), Source (directory source ID or `-`), User (actor or System), Message (truncated). Details button opens the full entry.
- **Details dialog:** Log entry with the full message text, time, user and area.

## Notifications {#notifications}
- **Route:** `/notifications`
- **Purpose:** Results of nightly syncs, failed syncs (started by hand or on schedule) and other things the admin should know about. The unread count shows on the sidebar.
- **Header:** Mark all read (button; disabled when nothing is unread).
- **Each notification** (read-only card)
  | Item | Meaning |
  |---|---|
  | Level badge | `error` shown in red; other levels in grey. |
  | Title | Short summary. |
  | Time | When it was raised. |
  | Body | Detail text (monospaced). |
  | Mark read | Marks one notification read. Dimmed once read. |

## Log entry {#log-entry}
Click a log row to see the full message, time, user and area.

## Test email result {#test-email-result}
After **Test email** sends, the result says whether the mail server accepted it, or why not.
