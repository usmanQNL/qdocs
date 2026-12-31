# Teams in your app

A **team** is a group your app creates for a signed-in user, for example a party or a project. QuellDAP keeps it, and
your app runs it. Teams are a Premium feature.

## Turn it on

An admin ticks **teams** under the Permissions and API tab of your client app. Without that scope, every team call
answers 403.

## What your app sends

- Every team call needs the user's QuellDAP access token from the sign-in, in the `X-QuellDAP-User-Token` header.
  The token must belong to an enabled user of your app. Background jobs cannot create teams.
- `POST /api/teams` with `name` and `description`. The description is required. `endDate` (YYYY-MM-DD) is optional.
- The name cannot match an AD group or an admin-made group, ignoring case. Teams may share a name, in one app or across
  apps; the team's ID tells them apart. Each app can have up to 100 teams.

## Who may change a team

The **owner** is the user who created it. Only the owner can rename the team (same name check), change the description
or end date, add or remove members, or delete the team. The creator is recorded and never changes.

## Hand a team over

The owner offers the team to another user with `POST /api/teams/{id}/transfer`. The team stays with the owner until that
user accepts with `POST /api/teams/{id}/transfer/accept`, or turns it down with `.../transfer/decline`. The offered user
finds waiting offers with `GET /api/teams/pending/for-me`.

## End dates

After its end date a team is disabled. It stops counting in every membership check. A later end date turns it back on.

## Routes

| Method and path | What it does |
| --- | --- |
| `POST /api/teams` | Create a team for the signed-in user. |
| `GET /api/teams` | The app's teams. |
| `GET /api/teams/{id}` | One team. |
| `PATCH /api/teams/{id}` | Owner only: rename, or change the description or end date. |
| `POST /api/teams/{id}/transfer` | Owner only: offer the team to a user. |
| `POST /api/teams/{id}/transfer/accept` | The offered user becomes the owner. |
| `POST /api/teams/{id}/transfer/decline` | The offered user declines. |
| `GET /api/teams/pending/for-me` | Teams offered to the signed-in user. |
| `DELETE /api/teams/{id}` | Owner only: delete the team. |
| `POST /api/teams/{id}/members` | Owner only: add members by user GUID. |
| `DELETE /api/teams/{id}/members` | Owner only: remove members by user GUID. |
| `GET /api/teams/for-user/{user_guid}` | The teams this user belongs to, leaving out disabled ones. |

The full list with auth and licence is in the API reference.

## Limits to know about

- Teams work for apps that sign users in through **OpenID Connect**. Support for the hosted login forms is coming.
- A sign-out takes effect when the user's access token expires, which is 15 minutes by default.
- Without the Premium licence, creating a team answers 402. Existing teams keep working, and admins manage them in the
  Admin UI either way.
