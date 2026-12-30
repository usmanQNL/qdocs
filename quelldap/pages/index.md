# <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>

**Your AD directory, simplified.**

<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> keeps a local copy of your Active Directory users, groups and distribution lists, so your apps can
ask who is in a group without querying AD each time. You can build local groups on top of AD without write
access to it, give your apps sign-in and permissions, and serve the directory over LDAP to tools that expect AD.

## Start here

- **Installing it:** [Download and install](install/index.md), then [First run](install/first-run.md).
- **Running it:** [Administer <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>](admin/index.md) covers every screen of the Admin UI.
- **Connecting an app:** [Connect your apps](apps/index.md) covers sign-in, the API, LDAP and the examples.
- **Checking what your licence includes:** [Licence tiers](reference/tiers.md).

## What it does

- Copies users, groups and nested membership from one or more AD or LDAP sources. It never writes back to them.
- Adds [local users, groups and departments](guide/local-users.md), with or without AD.
- Holds [permission sets](guide/access-control.md) for your own apps.
- Offers sign-in through OpenID Connect, SAML 2.0 and a hosted or embedded login form, with two-step verification.
- Serves a read-only [LDAP directory](guide/ldap-directory.md) to Jira, GitLab, Grafana, Outlook and others.
