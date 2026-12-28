# Permission sets

## Permission sets page {#access-sets}
- **Route:** `/permission-sets` (`/access-sets`, `/access` and `/url-access` redirect here)
- **Purpose:** Named lists of values, such as EDIT, DELETE and VIEW. A set can be attached to many client apps. Removing a set is refused while any app has it attached.
- **List:** one row per set with its name, key, values as pills, and the apps it is attached to (links to `client-apps`).
- **Actions:** New (opens `access-set-editor`), Edit, Remove (confirmation; disabled while attached).

## Permission set editor {#access-set-editor}
  | Field | Editable | Meaning |
  |---|---|---|
  | Name | Yes | Required. Friendly name. |
  | Key | Yes | Lowercase identifier. Filled from Name until edited. Letters, digits, `_`, `.`, `-`; up to 64 characters. |
  | Description | Yes | Optional. |
  | Values | Yes | Words in the set, typed then space to make pills. Uppercase. Required (at least one). Example: VIEW EDIT APPROVE. |

## Attached groups on an app
Each client app's edit form has a Permissions section (see `client-apps`):
- **Permission sets:** checkboxes for the sets this app uses.
- **Groups on this app:** the custom and directory security groups admitted to the app, each with checkboxes for the values it holds (only values the app's attached sets declare). Only members of an attached group may sign in. Distribution lists cannot be attached.
- **User attributes to return** and **Group attributes to return:** tick lists of the attributes the app receives, drawn from the directory fields, synced attributes and custom attributes. New apps start with the normally accessible ones ticked.
