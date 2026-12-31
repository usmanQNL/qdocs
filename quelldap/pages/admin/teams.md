# Teams

## Teams {#teams}
- **Route:** `/teams`
- **Purpose:** Every team that connected apps created, across all apps. A team is a group a client app makes for its own use. Admins can see and change them here. Teams are kept apart from your directory groups: they never appear in LDAP, OIDC or SAML, and directory sync never reads them.
- **Needs:** the Premium licence (`app-teams`). The page itself works with any licence; the app routes that create and change teams need Premium.
- **Filters:** App (including "Deleted app (kept)" for teams kept after their app was deleted), and Creator (a user name or GUID).
- **Columns:** Name, App, Owner, End date, Status (active, or disabled after its end date).
- **Members:** the Members button opens a team's members. Add a member by GUID, sAMAccountName or mail address, or remove one. Admins can do this for any team.
- **Owner:** type a user and save to make them the owner. Admins can do this at any time.
- **Rename:** rename a team from its row. The same name rules apply as for the app.
- **End date:** change it, or clear it so the team never ends.
- **Delete:** removes the team after a confirmation.
- **Kept teams:** when an app is deleted you choose whether its teams stay (run by admins from here) or are deleted with it.
- **Alerts:** seven days before a team's end date its owner gets an email and admins get an alert. A team whose owner's account is disabled or removed keeps working, and admins are alerted to pick a new owner.

Teams are created by the app, not here. See [Teams in your app](../apps/teams.md) for what an app can do, and [Client apps](client-apps.md) for the `teams` scope.
