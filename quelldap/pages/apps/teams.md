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
  apps; the team's ID tells them apart. Each app may hold up to its team limit (default 100, set in Client apps).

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
| `POST /api/oidc/renew` | Fresh access token for the same user (client ID, client secret and the current token). |
| `GET /api/app-features` | Which paid features the app can use (`licensed`, `permitted`, `available`). |
| `GET /api/teams/for-user/{user_guid}` | The teams this user belongs to, leaving out disabled ones. |

The full list with auth and licence is in the API reference.

## Keep the owner's token fresh

A token lasts 15 minutes. The app renews it with `POST /api/oidc/renew`, sending its client ID, its client secret and the
current token, and gets a fresh one for the same user. The renewal window is 8 hours at most. The Python and npm packages
do this for you:

- **At sign-in:** keep the access token in the app's server-side session. Python: `remember_access_token`. npm: keep it
  in the app's server session with the login token exchange.
- **For each team call:** get the token with `access_token_for_api` (Python) or `accessTokenForApi` (npm). It renews
  the token within 60 seconds of expiry.
- **At sign-out:** `forget_access_token` (Python) or `forgetAccessToken` (npm) drops the token, so the app stops renewing.

The token never goes into the user record the app shows on a page. Packages 0.3.3 are not published yet.

## Sign-out and the sign-in method

- **OpenID Connect and the QuellDAP hosted login form:** signing out of QuellDAP ends team changes at once.
- **The app's own login form:** the app drops its token at sign-out. QuellDAP has no central session for that form.
- **SAML:** sign-in through SAML cannot create or change teams yet.

An app may create a team minutes after the owner asked for it, with the browser closed, as long as the owner's token is
valid.

## Limits to know about

- Each app has its own team limit (default 100). Lowering it never removes teams. `GET /api/app-features` tells the app
  whether `app-teams` is available to it.
- Without the Premium licence, creating a team answers 402. Existing teams keep working, and admins manage them in the
  Admin UI either way.
