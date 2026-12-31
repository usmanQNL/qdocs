# Settings

## Settings {#settings}
- **Route:** `/settings`
- **Purpose:** Runtime settings for the whole server: logging, schedules, safety limits, client app and secret rules, password checks, LDAP directory behaviour, local accounts, password policy, admin sessions, and the LDAP listener, alerts and admin MFA. Each card saves on its own button; the lower form has one Save settings button for the directory-wide cards.
- **Not here:** the AD server and service account (set per source on `sources`); SECRET_KEY, database URL, admin API key and log file path (stay in `.env`).
- **Cards** (in page order): Connection Security Summary, Logging and updates, Scheduler and time zone, Network and HTTPS, Client certificates (mutual TLS), HTTPS certificate, UI server key, LDAP listener, Failure alerts, Two-step admin sign-in, OU paths, Schedule, Safety and defaults, Client apps, Password checks, Password policy, LDAP directory, Local users and groups, Admin sessions, Reset local data.
- **Jump menu:** a sticky "On this page" list on the right (xl screens and wider) lists every card above and highlights the one in view. Hidden on narrower screens.

## Logging and updates {#settings-logging}
- **Where:** top card on `settings`. Logs always go to the console. The log file is set in `.env`.
  | Field | Editable | Meaning |
  |---|---|---|
  | Log level | Yes (select) | Verbosity from the server's list of levels. Applies at once. |
  | Log file | No | Path of the log file and the number of backups kept. The full log goes to this file and a `-errors` file beside it. "Not written to a file" when none. |
  | Check GitHub for new releases | Yes (switch) | Lets <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> check for a new release, at most every 12 hours. Turn off on offline installs. |
  | Release repository | No (read-only text) | Public repository the update check reads releases from. Hard-coded in the server (`RELEASES_REPO`), not a setting. |
  | Save | Action | Stores level and update check. |

## Scheduler and time zone {#settings-scheduler-timezone}
- **Where:** `settings`. Saved with its own Save schedule button. Changes apply after a restart (the page shows Restart needed).
  | Field | Editable | Meaning |
  |---|---|---|
  | Run the scheduled jobs | Yes (switch) | Off on a second node that shares the database. |
  | Time zone | Yes | IANA name such as `Europe/London` or `Etc/GMT-3`. Sync times are read in this zone. Refused when unknown. |

## Network and HTTPS {#settings-network-https}
- **Where:** `settings`. Saved with its own Save network settings button. Restart needed for CORS origins and the redirect port; the rest applies at once.
  | Field | Editable | Meaning |
  |---|---|---|
  | Public address | Yes | Address of this server, used as the OpenID Connect issuer. Empty: the address the request came in on. Must start with http(s):// and have no path. |
  | Browser origins (CORS) | Yes; restart | Origins allowed to call the API, comma separated. The development origins (localhost:5173, 127.0.0.1:5173) are always allowed and listed under the field. |
  | HTTP redirect port | Yes; restart | Plain-HTTP port that only redirects browsers to HTTPS. 0 turns it off. It must differ from the HTTPS port; if another program holds it, <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> starts without the redirect. |
  | HSTS max-age | Yes | Seconds browsers remember HTTPS. 0 sends no header. Up to two years. |
  | Trusted proxies | Yes | IPs or CIDR ranges of reverse proxies whose forwarded headers are believed. |
  | Client certificate header | Yes | Header a trusted proxy puts the client certificate in. Letters, digits and hyphens. |

## Database {#settings-database}

Route: Settings. Choose the database type, then fill in its address. SQLite takes one file path; PostgreSQL, MySQL and MariaDB take the host, port, database name, user and password.

- **Test connection** checks the address, creates the database if it is missing (when the account may), and writes and deletes a test row. It changes nothing.
- **Save database** stays disabled until the test passes for the values shown. Changing a value needs a new test.
- Save asks whether to copy the current data. **Copy data and switch** copies every table into the new database, which must be empty. **Start empty** begins with a new database.
- The switch writes `QUELLDAP_DATABASE_URL` to `.env` and restarts <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. A full-screen overlay (`settings-database-switching`) stays up until <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> answers again, then asks you to sign in.
- The old database is not changed. Switching back is the same steps in reverse.
- Non-SQLite types need the Enterprise licence (`database-backends`).

## HTTPS certificate {#settings-https-certificate}
- **Where:** `settings`. Saved with Generate or Upload and check. An expired or not yet valid upload is refused. A saved certificate applies at the next start of <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>; the page shows "Restart <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> to use the saved certificate" until then.
  | Field | Editable | Meaning |
  |---|---|---|
  | In use (read-only status) | No | Subject, expiry and SHA-256 of the certificate the server uses, and whether it was saved here or comes from `.env`. |
  | Trial and rollback notes (read-only) | No | "On trial" until the next start confirms the new certificate. The previous certificate is kept for rollback. |
  | Host names for a self-signed certificate | Yes (comma-separated) | Names put in the certificate. Used with Generate. |
  | Generate | Action | Creates a self-signed certificate for those names and saves it on trial. |
  | Certificate (PEM, with intermediates) | Yes (text) | Your certificate. Checked against the key before it is saved. |
  | Key (PEM) | Yes (text) | Your private key. Stored in the data folder, with restricted permissions. |
  | Key password | Yes (password, eye icon) | Only for an encrypted key. Stored encrypted with the secret key. Wrong passwords are refused. |
  | Upload and check | Action | Checks that the key opens, belongs to the certificate, and that the server can load the pair; then saves it. |

## Client certificates {#settings-client-certs}
- **Where:** `settings`. Saved with its own Save client certificate settings button. The CA file applies after a restart. A file that is not a certificate is refused. If it later goes missing or breaks, <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> starts without client certificates, and apps that must present one are refused until it is fixed.
  | Field | Editable | Meaning |
  |---|---|---|
  | CA certificate file | Yes; restart | Full path to the CA that issues app certificates. The file must exist on the server. Empty turns the feature off. |
  | Require a certificate from every app | Yes (switch) | Every app must present a certificate. Needs the CA file and a license with the client-certs feature to turn on. |

## LDAP listener {#settings-ldap-listener}
- **Where:** `settings`. Needs the LDAP listener licence feature. Changes apply after a restart.
  | Field | Editable | Meaning |
  |---|---|---|
  | Listener on | Yes (switch) | Starts the read-only LDAP server. |
  | LDAPS port | Yes (number, 0 = off) | Port for LDAP over TLS (usually 636). |
  | LDAP port with StartTLS | Yes (number, 0 = off) | Plain port upgraded with StartTLS (usually 389). StartTLS is required. |
  | Base DN | Yes (text) | Empty means it is worked out from the OU paths. Example `DC=corp,DC=example,DC=com`. |
  | Save listener settings | Action | Stores these; restart to apply. |
  | Certificate | No (see HTTPS certificate card) | The listener uses the same certificate as HTTPS. Generate, upload and trial live in the HTTPS certificate card (`settings-https-certificate`). |
  | Download the certificate to trust | Action | Saves the public certificate (`quelldap-ldap-ca.crt`) to install on connecting apps. |

## LDAP relay status {#settings-ui-server-ldap-relay}
- **Where:** `settings`, inside the UI server key card. Read-only.
  | Field | Editable | Meaning |
  |---|---|---|
  | LDAP relay line | No | Whether bind tokens can be signed (needs the signing key) and how long a token lasts. Nothing is cached. |


## Email and failure alerts {#settings-alerts}
- **Where:** `settings`. Needs the alerts licence feature. The SMTP server and From address also send account notices and the email of client apps. Alerts report a failed nightly sync. Save before sending a test.
  | Field | Editable | Meaning |
  |---|---|---|
  | Send alerts | Yes (switch) | Turns alerts on. |
  | SMTP host | Yes | Mail server for email alerts. |
  | SMTP port | Yes (number) | Mail server port. Empty or zero is saved as 587. |
  | From address | Yes | Sender address. |
  | Recipients | Yes (comma-separated) | Addresses that receive the alert. |
  | SMTP user | Yes | Mail login name. |
  | SMTP password | Yes, write-only | Stored encrypted. Blank keeps the stored one. |
  | Use STARTTLS | Yes (switch) | Upgrades the mail connection to TLS. |
  | Webhook URL | Yes | Receives a JSON POST with level, title and body. Must be `https://`. |
  | Save alerts / Send test | Action | Save stores; Send test sends a test to each channel and reports failures (see Logs). |

## Two-step admin sign-in {#settings-admin-mfa}
- **Where:** `settings`. Turns on a TOTP code (authenticator app) in addition to the admin key.
  | Item | Editable | Meaning |
  |---|---|---|
  | On / Off badge | No | Current state, with the enrolment date and number of recovery codes left. |
  | Set up two-step sign-in | Action | Shows a QR code and a text key to add to the authenticator app. |
  | Code from the app | Yes | Six-digit code to confirm set-up. |
  | Turn on | Action | Enables MFA and shows the recovery codes once (each works once). |
  | Recovery codes | Read-only once | Shown once, with Copy. |
  | Current code | Yes | Code needed for New recovery codes or Turn off. |
  | New recovery codes | Action | Replaces the recovery codes. |
  | Turn off | Action (confirmation) | Admin key alone signs in again. |

## Connection Security Summary {#settings-security}
- **Where:** `settings`, first card, read-only. The port is set in `.env`; the rest is shown so you can check it.
  | Row | Meaning |
  |---|---|
  | HTTPS only | On when TLS (or a trusted proxy) is in front and plain HTTP is refused. Off means development only. |
  | HSTS | How long browsers remember to use HTTPS. Set under Network and HTTPS. |
  | Connection to AD | Encrypted (LDAPS or StartTLS) with certificate checks; shows the problem if any. |
  | Client certificates | Whether a client CA file is set (under Client certificates). Required per app on `client-apps`. |
  | Plain passwords | Refused or accepted. See "Refuse plain passwords" under Password checks. |

## Sync schedule {#source-sync-schedule}
- **Where:** `sources`, in Edit (source disabled). Nightly full sync on/off and time, periodic refresh on/off and minutes, weekday incremental times, and the deletion guard (% of this directory's objects a sync may delete at once). Only this directory. Saved with the Save button of the edit form. Needs the advanced-sync licence feature for periodic refresh and incremental times.

## Schedule {#settings-sync-schedule}
- **Where:** `settings`. Defaults for new sources only; each source sets its own on Sources. Includes Deletion guard for new sources.
- **Where:** `settings`. Syncs run from the directory sources.
  | Field | Editable | Meaning |
  |---|---|---|
  | Nightly full sync (time, on/off) | Yes | Time of the nightly full re-read of everything. Safety net for changes an incremental sync missed. |
  | Periodic incremental sync (every N minutes, on/off) | Yes; on/off needs `advanced-sync` | Optional incremental refresh between nightly syncs, to catch disables and moves made directly in AD. Interval 5 to 1440 minutes. |
  | Incremental sync times | Yes; needs `advanced-sync` | Up to 24 times of day. Each has day toggles (Mon to Sun) and a time. An incremental sync runs at each time on the chosen days, in server time. Add time, Remove. |

## Safety and defaults {#settings-safety}
  | Field | Editable | Meaning |
  |---|---|---|
  | Deletion guard (%) | Yes (0 to 100) | A sync stops rather than delete more than this share of cached objects at once. |
  | Keep the activity log for (days) | Yes (0 to 3650) | Older log lines and notifications are deleted after the nightly sync. 0 keeps them forever. |
  | Include disabled users by default | Yes (switch) | Shows disabled users in user and group member lists. Apps can override per request. |

## Client apps {#settings-client-apps}
  | Field | Editable | Meaning |
  |---|---|---|
  | Access token lifetime (minutes, 1 to 1440) | Yes | How long a token an app gets from its secret lasts. |
  | Rotate secrets every (days, 1 to 3650) | Yes | After this, apps are told to rotate. The client library does it automatically. |
  | Grace period for old secrets (hours, 0 to 720) | Yes | A replaced secret keeps working this long, so rotation never breaks an app. |
  | Block apps that never rotate | Yes (switch) | Rejects secrets older than the rotation age plus the grace period. |

## Password checks {#settings-password-checks}
  | Field | Editable | Meaning |
  |---|---|---|
  | Refuse plain passwords | Yes (switch) | Only accepts passwords encrypted to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s public key (`password_jwe`). Turn off only while an old app is updated. |
  | Replace the encryption key every (days, 1 to 365) | Yes | Password encryption key rotates on this schedule; the previous key works for one more period. |
  | Keep stored AD passwords for (hours, 1 to 720) | Yes | How long a password <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> kept from an AD sign-in can sign a person in without AD. After this it counts as expired, and sign-in goes to AD. |

## LDAP directory {#settings-ldap-directory}
- **Where:** `settings`. <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s read-only LDAP server for apps that expect Active Directory. Apps bind with a client app that has the `ldap` scope. People bind with their own password; AD accounts are checked live against AD.
  | Item | Editable | Meaning |
  |---|---|---|
  | Listener status (read-only) | No | On or Off, ports, base DN, local groups container, and app bind DN pattern `CN=<client ID>,OU=Apps,…`. |
  | Let people bind with their password (switch) | Yes; needs `ldap-listener` | Needed by apps that sign users in by binding as them (Grafana, GitLab, VPNs). |
  | People can search the directory (switch) | Yes; needs the bind switch on and `ldap-listener` | As in AD. Off: someone bound as themselves sees only their own entry. |

## Local users and groups {#settings-local-users}
- **Where:** `settings`. Accounts created in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. Over LDAP they look exactly like AD accounts.
  | Field | Editable | Meaning |
  |---|---|---|
  | Users go in | Yes (text, placeholder shows the default CN=Users container) | Container DN for new local users. Empty uses the default, as in AD. |
  | Groups go in | Yes (text) | Container DN for new local groups. Existing groups stay where they are. |
  | Sign-in name suffix | Yes (text) | New users sign in as `username@<suffix>`. |

## Password policy {#settings-password-policy}
- **Where:** `settings`. For local users. Passwords are stored as Argon2id hashes and cannot be read back.
  | Field | Editable | Meaning |
  |---|---|---|
  | Minimum length (8 to 256) | Yes | Characters required. |
  | Require complexity (switch) | Yes | Three of upper case, lower case, digit and symbol, and not the account name. |
  | Remember previous passwords (0 to 24) | Yes | Previous passwords that cannot be reused. Admin resets are exempt. |
  | Password expires after (days, 0 to 3650) | Yes | 0 means never, which NIST SP 800-63B recommends. |
  | Lock the account after (failures, 0 to 100) | Yes | Failed sign-ins in the window that lock the account. 0 turns lockout off. |
  | Count failures over (minutes, 1 to 10080) | Yes | Window for counting failures. |
  | Keep it locked for (minutes, 1 to 10080) | Yes | Lockout length, or until an admin unlocks it. |

## Admin sessions {#settings-admin-sessions}
- **Where:** `settings`.
  | Field | Editable | Meaning |
  |---|---|---|
  | Sign out after inactivity (minutes, 5 to 1440) | Yes | Idle timeout for admin sessions. |
  | Sign out after at most (hours, 1 to 168) | Yes | Maximum session length. |
  | Admin key works without a code (switch) | Yes | With MFA on, scripts calling the API with the admin key are refused. Turn on only if automation needs it; a client app is preferred. |

## Reset local data {#settings-reset-local}
- **Where:** bottom of `settings`. Destructive; needs a typed confirmation.
  - **What it removes:** local groups, permission sets, apps, and local users.
  - **What it keeps:** directory sources, their synced users and groups, settings and the admin login.
  - **Confirmation dialog:** type `RESET` to enable Reset local data.


## More settings cards

### Database switching {#settings-database-switching}
Shown while <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> saves a new database choice and restarts. Wait for the page to come back.
Before saving, **Test connection** checks the new database. Saving can copy every table into the new, empty
database. The old database is not changed. Databases other than SQLite need the `database-backends` licence feature.

### Languages {#settings-languages}
Choose which languages are offered and the default. You can upload, download and remove language files.
Sign-in, password reset and two-step verification pages follow the person's language.

### Two-step verification rules {#settings-mfa-rules}
Everyone signs in with two-step verification. Someone who has not set it up is sent to a public setup page, where
their username and password are checked first. You can limit that page to your own networks and set a
cooling-off period. Leaving the network list empty allows any network. Limiting it helps against outside
attackers, but blocks staff who work remotely.

### Windows sign-in (Kerberos) {#settings-kerberos}
Shows whether the Windows sign-in module is installed. The module is not available yet.

### Profile and password page style {#settings-self-pages}
Plain CSS, up to 20,000 characters, for the Profile and Change password pages. After a change, people are sent
back to the app they came from. To style the boxes, select `[data-slot="card"]`.

## About {#about}
Open **About** in the left menu to see the version, the update status and the licence. It is read-only.

### Licence in About {#about-license}
Shows the licence holder, tier, expiry, licensed features and the last online check-in, with a link to manage it in Settings.

## License and updates {#settings-license-updates}
The card under the security summary. It shows the licence and whether a newer release is available.

### Licence file {#settings-license}
**Upload license** installs a new licence file, with no restart. Earlier licences are kept, and **Restore** brings one back. There is no Restore button for a licence that has expired or been revoked.

If a licence is revoked, paid features turn off at once, and seven days later your users can no longer sign in to your apps. A banner on every Admin UI page shows the date. The Admin UI stays open so you can upload a new licence. Being offline, seat limits and expiry never stop sign-ins. For severe misuse the licence holder can revoke immediately, and sign-ins then stop at the next check with no seven days. <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> also tells the licensing server when a licence file is refused because its signature does not match: the licence ID, the reason and the time, never the file.

### Prepare an update {#settings-update}
On an installed copy, **Prepare update** downloads the new release, checks it and writes a database backup before anything is replaced.

### Update ready {#update-ready}
The dialog that appears when the update is prepared. Follow its steps to finish. See [Update and back up](../install/update-backup.md).

### Confirm a reset {#settings-reset-local-confirm}
Type `RESET` to enable **Reset local data**. See [Reset local data](#settings-reset-local).
