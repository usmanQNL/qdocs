# Licence tiers

Each tier includes the one before it. A licence lists the features it includes; **Settings** and **About** show yours.
A feature your licence does not include is refused by the API as well as the Admin UI.

| Tier | Adds |
| --- | --- |
| Free | Local users and groups, client apps, the LDAP listener |
| Business | A remote AD or LDAP source, scheduled and advanced sync, alerts, AD password verifier, import to local, per-source settings, single sign-on, several admins with roles, QuellGather support, email for client apps |
| Premium | Custom attributes, the org chart, the custom login form, navbar tiles for your own apps, teams that connected apps create |
| Enterprise | Several directory sources, PostgreSQL, MySQL and MariaDB, client certificates, encrypted passwords, Kerberos (module not yet available) |

A paid licence checks in with the licensing server and needs a successful check-in at least every 30 days.
An expired licence keeps paid features on for 14 days. Expiry, seat limits and being offline never block sign-in. A revoked licence is the one exception. A normal revoke stops client-app sign-in seven days after the server hears of it. An immediate revoke stops it at the next check-in. The Admin UI stays open either way.
