# Departments and directory changes

## Departments {#departments}
- **Route:** `/departments`
- **Purpose:** One record per department, made from the department text on users. Its ID (`dept:5`) never changes, so apps can keep pages and permissions on it. Nothing is written to AD.
- **Header:** New department (button). **Filter:** name, earlier name or owner.
- **Table**
  | Column | Meaning |
  |---|---|
  | Name | With "Also:" and the earlier or merged names that still find this record. |
  | ID | What apps store. |
  | Owner | Set by an admin. Shows Not active when the owner is disabled, ended or deleted. |
  | People | Active users, and how many more are not active. |
  | Description | Optional note. |
  | Edit, Merge | Open `department-edit` and `department-merge`. |
  | Delete | Only for a department that nobody is in (confirmation). |

## New department and Edit department {#department-new}
- **Fields:** Name (required), Description, Owner (search any AD or local user; Clear owner removes them).
- A new name is written to local users. Users synced from AD keep the text AD has, and the old name still leads to the record.

## Merge departments {#department-merge}
- **Purpose:** Folds another record into this one, for a department that was renamed in AD and came back as a new record. This one keeps its ID.
- **Fields:** Department to merge in; Use the name of the department that is merged in (switch, off by default).
- **Button:** Merge departments. The dialog says what will happen first. It cannot be undone.

## Directory changes {#directory-changes}
- **Route:** `/changes`
- **Purpose:** What connected apps are told through the change feed (`GET /api/changes`), newest first. Each object shows once, with its latest state. Read-only.
- **Filter:** Everything, Users, Groups, Departments, Memberships. **Buttons:** Refresh, Newer, Older (50 per page).
- **State:** Active, Disabled, Account ended, Deleted, Removed (memberships) or Added or changed.
