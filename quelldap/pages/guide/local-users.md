# Local users, groups and departments

<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> can hold its own users, security groups and distribution lists,
next to the ones synced from AD or with no AD at all. That lets an
organisation that only uses AD for accounts and groups move off it.

- **Indistinguishable over LDAP.** Local objects get an objectGUID, an
  objectSid from <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>' own domain SID, AD's `userAccountControl`,
  `groupType`, `sAMAccountType`, `pwdLastSet` and friends, and live under
  `OU=Users,OU=QuellDAP,<base DN>` by default (change it in Settings), and local groups go in
  `OU=Groups,OU=QuellDAP,<base DN>`. Apps cannot tell
  them from AD objects. Only the REST API says where an object came from:
  every user and group has `"source": "AD" | "local"` (local groups say
  `"local"`), and `/api/users` and `/api/groups` take `?source=`.
- **Mixed membership.** A local group can hold AD users and groups as well as
  local ones. Members are kept by GUID, so an AD rename or move does not
  drop them.
- **Unique names across both sources.** sAMAccountName (shared by users and
  groups, as in AD), userPrincipalName, mail and DN must be unique. Creating
  a local object with a name AD already uses is refused. If AD later brings
  in an object whose name a local object already has, the sync skips it and
  lists it under `GET /api/local/conflicts` (and on the dashboard). Rename or
  delete one side, then run a full sync.
- **Passwords** are Argon2id hashes; nothing recoverable is stored. Settings
  has the policy: minimum length (12), AD-style complexity, history (5),
  optional expiry (off), and lockout (5 failures in 15 minutes locks for 15
  minutes). New users get a generated temporary password shown once, and
  must change it before signing in anywhere: people do that at
  `https://<quelldap>/change-password`, apps with their own screen call
  `POST /api/auth/change-password`. Admins can reset (and unlock) from the
  user's Password tab or `POST /api/local/users/{id}/password`.
- **End dates.** Give a vendor or temporary worker a last day (Users, New user, or the Edit tab of an existing one; `accountExpiresAt`
  in the API). They can sign in through that day, in the server's time zone. After it, sign-in is refused
  everywhere, their central session ends, and the change feed reports them as `expired`. Clear or move the
  date to let them back in.
- **Sign-in routing.** `/api/auth/validate` and LDAP binds check a local
  user's password locally and send everyone else to AD. The answers have the
  same shape either way (`account_restricted` with "user must reset
  password", "account locked out", "password expired", "account disabled").
- **No AD.** Add no directory source on the Sources page (or disable it), and
  set `QUELLDAP_LDAP_BASE_DN`, for example `DC=acme,DC=org`. <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> then runs
  on local objects only: no syncs, and unknown names are simply wrong credentials.

### Departments

<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> keeps one record per department, made from the department text on users (AD and local). The record has
an ID that never changes, plus a description and an owner that you set on the **Departments** page. When a department is
renamed in AD, a new record appears; use **Merge** to fold it into the old one, and apps keep everything they
stored under the old ID. Nothing is written to AD.

Admin endpoints live under `/api/local` (`users`, `groups`, `conflicts`,
`info`); see `/docs`.
