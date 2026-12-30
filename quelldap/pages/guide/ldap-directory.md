# LDAP for Jira, GitLab, Outlook

Apps that only know how to talk to Active Directory can use <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>
instead. It runs a **read-only** LDAP server next to the API:

```
# UI server environment
QUELLDAP_UI_LDAP_ENABLED=true
QUELLDAP_UI_LDAP_LDAPS_PORT=636   # TLS from the first byte
QUELLDAP_UI_LDAP_PORT=389         # StartTLS required before bind or search
```

It runs in the UI server (`python -m app.ui_server`), not the API. Turn it on there with
`QUELLDAP_UI_LDAP_ENABLED=true`; the LDAPS port defaults to 636
(`QUELLDAP_UI_LDAP_LDAPS_PORT`). It uses the HTTPS certificate unless `QUELLDAP_LDAP_TLS_CERT_FILE` /
`_KEY_FILE` are set. It will not start without a certificate. On 389 only the
RootDSE can be read before StartTLS, so passwords never cross the wire in the
clear.

**What apps see.** Users and AD groups keep their real AD DNs and attributes
(binary `objectGUID` and `objectSid`, `sAMAccountName`, `userPrincipalName`,
`userAccountControl`, `whenChanged`...), so choose "Microsoft Active
Directory" as the directory type. `memberOf` and `member` include local
groups, which appear as security groups under
`OU=Groups,OU=QuellDAP,<base DN>`. The base DN is the `DC=` part of your OU
paths (override with `QUELLDAP_LDAP_BASE_DN`). Supported: subtree, one-level
and base searches, AD-style filters including
`userAccountControl:1.2.840.113556.1.4.803:=2` (bit flags) and
`memberOf:1.2.840.113556.1.4.1941:=<group DN>` (nested membership, counting
local groups), paged results (1000 per page, like AD), compare, WhoAmI.
Adds, modifies, deletes and renames are refused.

**Who can bind.**

- *Apps* (the "bind account" in Jira and friends): register the app under
  **Client apps** with the `ldap` scope. Its bind DN is
  `CN=<client ID>,OU=Apps,OU=QuellDAP,<base DN>` (shown on the page) and its
  password is the client secret. A required client certificate applies to LDAPS
  too. LDAP apps can't rotate their own secret: after rotating, paste the new
  one into the app within the grace period.
- *People*: binding with their own DN, UPN, `DOMAIN\user` or username and AD
  password is checked live against AD, with the same 5-failures lockout guard
  as `/api/auth/validate`. **Settings → LDAP directory** can turn this off, or
  limit people to their own entry instead of the whole directory.
- Anonymous binds can read the RootDSE and nothing else.

**Jira example** (User Directories → Add → Microsoft Active Directory): host
`quelldap.corp.example.com`, port 636, Use SSL, username = the app's bind DN,
password = its secret, base DN `DC=corp,DC=example,DC=com`. Jira's default user
and group filters work as they are, nested groups included. Leave "Enable
Incremental Synchronization" off: it relies on AD's change tracking, which
<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> doesn't expose, so Jira does a full (cheap) sync instead.

**Outlook** can add <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> as an LDAP address book (File → Account
Settings → Address Books → LDAP, port 636, SSL, a bind account) for looking
people up. Mail, calendars and the Global Address List still come from
Exchange / Microsoft 365, and Windows sign-in, Group Policy, Kerberos and NTLM
remain AD's job.

Differences from AD worth knowing: OUs are shown only when they contain cached
objects; computers and contacts aren't cached; nested matching counts the
primary group (Domain Users), which AD leaves out; there is no global catalog
(3268/3269) or SASL/Kerberos bind.
