# Custom attributes

## Attributes {#attributes}
- **Route:** `/attributes`
- **Purpose:** Defines custom values that can be stored on users, groups and apps. Each attribute has one type. Name and type cannot change after creation: delete and recreate to change them.
- **Header:** New attribute (button).
- **Table** (read-only, with edit and delete per row)
  | Column | Meaning |
  |---|---|
  | Applies to | User, Group, or App. |
  | Name | Attribute name (letters, digits, underscores; starts with a letter; up to 64 characters). |
  | Type | Text, Number, True / false, List of text, List of numbers, or List of true / false. |
  | Description | Optional note. |
  | Edit (pencil) | Opens the edit dialog. |
  | Delete (trash) | Deletes the attribute and its values on every object of that kind (confirmation; cannot be undone). |

## New attribute {#attribute-new}
- **Opened from:** `attributes` (New attribute). Dialog.
  | Field | Editable | Meaning |
  |---|---|---|
  | Applies to | Yes | User, Group, or App. Fixed after creation. |
  | Name | Yes | Required. Pattern: a letter first, then letters, digits or underscores, up to 64 characters. Example: `cost_centre`. Fixed after creation. |
  | Type | Yes | Text (default), Number, True / false, or a list of any of these. No lists of lists. Fixed after creation. |
  | Description | Yes, optional | Up to 255 characters. |
- **Buttons:** Cancel, Create attribute.

## Edit attribute {#attribute-edit}
- **Opened from:** the pencil icon on `attributes`. Dialog. Name and type are shown read-only in the title and text.
  | Field | Editable | Meaning |
  |---|---|---|
  | Description | Yes | Up to 255 characters. |
- **Buttons:** Cancel, Save.

## Custom attribute values {#custom-attribute-values}
- **Where it appears:** the "Custom attributes" tab of `user-details` and `group-details`, and the Attributes dialog of `client-apps`.
- **Purpose:** Sets the values of the attributes defined for that kind on one user, group or app. The server checks each value and returns the reason if one is refused.
- **Fields** (one per defined attribute, read-only labels with a type badge; )
  | Control | Meaning |
  |---|---|
  | Text, Number | Single value. Numbers that do not parse are sent as text and refused by the server. Empty means no value. |
  | List types | One text box with comma-separated items. Empty means no value. Number lists and true/false lists are parsed item by item. |
  | True / false | Switch with True, False, or Not set (use Clear to unset). |
- **Button:** Save attributes. Empty when no attributes are defined for that kind (message points to `attributes`).
- **Note:** AD sync never changes these values.
