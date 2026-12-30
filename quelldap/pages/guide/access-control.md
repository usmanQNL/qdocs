# Permissions and client secrets

LDAP-aware apps (Jira, GitLab, ...) use the LDAP directory
and their own permissions. For homegrown and other web apps, <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> keeps
the permissions itself.

Under **Permission sets**, admins create **permission sets**: a named list of values, such as
`VIEW ADD EDIT DELETE APPROVE`. Words are free-form (letters, digits, `_ - . :`), case-insensitive and
stored uppercase. In the admin UI you type them into a box that turns each word into a removable pill
when you press space. One set can be attached to several apps.

Each **client app** then attaches the sets it uses, and the **groups** it admits (local groups or directory
security groups). For each attached group the admin picks which values of the app's sets that group holds on
this app. A user's values on the app are the union across every attached group they belong to, nested
membership included, with no duplicates. Nothing is implied: EDIT does not include VIEW unless VIEW is
attached too. Distribution lists are never attached.

Sign-in is decided the same way. Only members (direct or nested) of an attached group may sign in. An app
with no attached groups admits nobody, and the admin UI warns about it. This is enforced at OIDC, SAML and
login-form sign-in.

On the app's edit form, admins also pick which **user attributes** and **group attributes** the app
receives (directory fields and custom attributes). Those picks shape the OIDC ID token and userinfo, the SAML
assertion, the login form, and the LDAP replies to that app. Groups go out as objects, `{id, name, source, attributes}`.
Apps always get the basic LDAP attributes (DN, objectClass, cn, sAMAccountName, memberOf; groups also member).

Each app also has two navbar settings, set in the Admin UI or with `PATCH /api/clients/{id}`:
`show_in_navbar` with a `launch_url` on one of the app's registered origins. Putting your own apps in the navbar
needs `custom-login-form-and-navbar` (Premium and above). QuellGather's tile needs only `quellgather-support`
(Business and above), see [QuellGather](#).

`GET /api/self/apps` (the central sign-in cookie, like `/api/self/sessions`) returns the
apps to show in the navbar for the signed-in person: enabled, switched on, with a
launch URL, admitted by the app's restriction, and covered by the licence. Each item has `id`, `name`, `intro`,
`logo`, `launchUrl` and `product` (`"quellgather"`, or `null` for your own app).
Apps send the user as email, UPN, sAMAccountName or GUID, as JSON or as form fields, with the app's own token:

```bash
# Does the user hold EDIT on this app?
curl -X POST $QUELLDAP/api/access/check -H "Authorization: Bearer $TOKEN" \
  -d user=m@q.com -d value=EDIT
# -> {"allowed": true, "permissions": ["VIEW", "EDIT"]}

# Every value the user holds on this app: one call at sign-in, cache it for the session
curl -X POST $QUELLDAP/api/access/values -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  -d '{"user": "m@q.com"}'
# -> {"allowed": true, "permissions": ["VIEW", "EDIT", "DELETE"]}
```

A value no attached set declares is never held (`SAMPLE` -> `allowed: false`). Disabled, deleted or unknown
users are denied too. The **Test access** check in the admin UI runs the same rule.

## Client apps and secret rotation

New client IDs start with `qdl_` and new secrets with `qds_`.

Only registered apps (or the admin) can call the access endpoints. Register
each app under **Client apps**; it gets a client ID and secret for its `.env`
(shown once) and a set of scopes: `directory` (user
and group queries), `auth` (password validation) and `ldap` (bind to the
LDAP directory).

1. The app exchanges ID + secret for a 15-minute bearer token at
   `POST /api/oauth/token` (JSON, form body or HTTP Basic). The secret only
   travels on this call.
2. Token responses include `secret_rotation_due`. When it's true (default:
   secret older than 30 days), the app calls `POST /api/oauth/rotate-secret`
   with its current credentials, saves the new secret and uses it.
3. The old secret keeps working for a grace period (default 24 hours), so a
   crash between rotating and saving can't lock the app out.
4. Admins can rotate an app's secret, revoke it immediately, or disable the
   app. Optionally, secrets that are never rotated can be blocked.

Secrets and tokens are stored only as SHA-256 hashes. All of the timings are
in **Settings**.

The Python client does all of this for you, including
rewriting the secret in the app's `.env`:

```python
from quelldap_client import QuellDAPClient

qd = QuellDAPClient.from_env(".env")
qd.has_access("m@q.com", "payroll", "VIEW")  # -> True / False
```
