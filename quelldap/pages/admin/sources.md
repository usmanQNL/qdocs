# Directory sources

## Directory sources {#sources}
- **Route:** `/sources`
- **Purpose:** Each directory <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> caches (Active Directory or an LDAP server). A source lists its domain controllers in order: the first is used, the rest are failover. The Free tier allows one source.
- **Header:** New source (button; disabled without the `remote-directory` feature, and when a second source would be added without `multi-source`). Hover shows "Connecting a remote directory needs the Business tier (remote-directory feature)." or "Your license allows one source. Multiple sources need the Enterprise tier."
- **Table** (one row per source)
  | Column | Editable | Meaning |
  |---|---|---|
  | Source ID | No | Short ID, fixed after creation. "served as <suffix>" shows when another enabled source shares its domain suffix (the DN then includes OU=<id>). |
  | Name | No | Display name. |
  | Servers | No | Primary and failover URLs. |
  | Port | No | Port, or "default" (636 for ldaps://, 389 for ldap://). |
  | Status | No | SYNCING (sync running), DISABLED, SYNC FAILED (last sync failed), DISCONNECTED (last connection test failed), CONNECTED (last test or sync succeeded), NEW (not yet tested or synced). Details are on Logs. "No certificate trusted yet" shows under it while the source has no CA. |
  | Incremental sync | Action | Shown with the `advanced-sync` feature. Syncs changes since the last run. Needs the source enabled. |
  | Full sync | Action | Re-reads every account from this source and refreshes its data. Keeps stored passwords that are not yet expired. Needs the source enabled. |
  | Full sync and clear passwords | Action | As Full sync, and also expires every stored AD password of this source. Confirmation dialog first. Shown with the AD password verifier licence feature. |
  | Edit | Action | Opens the edit card. Only when the source is disabled. Hover on the disabled button shows "Disable the source to edit it." |
  | Test | Action | Checks that a server answers, using the source's TLS settings. Result shows in the status. Reads "Test and fetch certificate" while the source checks certificates but has no CA yet: the first server that answers has its certificate shown in `source-trust-certificate`. |
  | Enable / Disable | Action | Turns the source on or off. Enable is disabled, with the hover "Trust the server's certificate first: click Test", until a source that checks certificates has a CA. |
  | Reset | Action (needs `source-settings`) | Removes all users and groups synced from this source, then asks to type RESET. The source and settings stay. The next sync is full. |
  | Reset message | Action (needs `sso`) | Edits the message shown on the login form in place of self-service reset for this source's users. |
  | Delete | Action (confirmation) | Only when disabled. Deletes the source; a synced source also removes its cached users and groups. |

## Edit source {#source-edit}
- **Opened from:** Edit on a disabled source. Card above the table. The sources table is hidden while this card is open; it returns on Save or Cancel.
  | Field | Editable | Meaning |
  |---|---|---|
  | Name | Yes | Display name. |
  | Port | Yes | Empty means 636 for ldaps://, 389 for ldap://. |
  | Server URLs | Yes (one per line) | First is preferred; the rest are failovers. |
  | OU paths | Yes (one per line) | Directory branches to sync. Only objects under these paths are cached. |
  | UPN suffix | Yes | Completes sign-in names (for example `corp.example.com`). |
  | NetBIOS domain | Yes | Short domain name, used for `DOMAIN\user` sign-ins. |
  | Connect timeout (seconds) | Yes | Seconds to wait for a domain controller to answer (1 to 300). Default 10. |
  | Page size | Yes | Objects per page when syncing (1 to 1000; AD allows at most 1000). Default 500. |
- **Connection Security** (sub-card, stored with the source)
  | Field | Editable | Meaning |
  |---|---|---|
  | Use SSL/TLS | Yes (switch) | LDAPS for ldaps:// servers, StartTLS for ldap:// servers. Off is refused at sync unless `QUELLDAP_ALLOW_INSECURE_LDAP=true`. |
  | Check the server certificate | Yes (switch) | Checks the server certificate against the CA file. Off is refused at sync unless `QUELLDAP_ALLOW_INSECURE_LDAP=true`. |
  | CA file | Yes (shown while both switches are on) | Full path to the CA certificate that issued the directory's DCs. Empty: Test fetches the server's certificate to trust. |
  | Fetch certificate from server | Action | Shows the certificate the LDAPS server presents (subject, issuer, expiry, SHA-256). Save as this source's CA stores it, then the source must be saved too. |
- **Connection Credentials** (sub-card)
  | Field | Editable | Meaning |
  |---|---|---|
  | User name | Yes | Service account used to sync and check sign-ins. |
  | Password | Yes, write-only | Stored encrypted. Blank keeps the stored password. |
- **Save / Cancel:** The source must be enabled again after saving.

## New source {#source-new}
- **Opened from:** New source (button). Card above the table. The source ID is fixed once saved.
  | Field | Editable | Meaning |
  |---|---|---|
  | Source ID | Yes (required) | Lowercase short ID, for example `corp`. Fixed once saved. Used in the API as the source value. |
  | Name | Yes (required) | Display name, for example `Corp AD`. |
  | Servers, one per line | Yes (required) | Primary first, then failovers. Example `ldaps://dc01.corp.example.com`. |
  | Port | Yes | Optional. Empty means 636 (ldaps) or 389 (ldap). Digits only. |
  | OU paths, one per line | Yes (required) | Branches to sync, for example `OU=Staff,DC=corp,DC=example,DC=com`. Sync reads only these; with none, the sync fails with a message that points here. |
  | UPN suffix | Yes, optional | Completes sign-in names. |
  | Connect timeout (seconds) | Yes | Seconds to wait for a domain controller to answer (1 to 300). Default 10. |
  | Page size | Yes | Objects per page when syncing (1 to 1000; AD allows at most 1000). Default 500. |
  | Connection Security: Use SSL/TLS, Check the server certificate | Yes (switches) | Start on (built-in default). Same meaning as on `source-edit`. |
  | Connection Security: CA file | Yes, optional | Path to the CA certificate file, if you have it. Empty: the source is saved disabled and Test fetches the server's certificate to trust. |
  | Connection Credentials: User name | Yes | Service account used to sync and check sign-ins. |
  | Connection Credentials: Password | Yes, write-only | Stored encrypted, never shown again. |
- **Button:** Save source. Needs source ID, name, servers and OU paths.

## Trust the server's certificate {#source-trust-certificate}
- **Opened from:** the first successful Test of a source that checks certificates but has no CA yet. Dialog.
- **Shows:** host and port, subject, issuer, expiry and SHA-256 fingerprint of the certificate the server presented. Compare the fingerprint with the one on the domain controller.
- **Buttons:** Trust certificate (saves it as the source's CA file, stored with the source, and logs the fingerprint; the source can then be enabled), Not now.
- **Edit source:** Save is disabled until at least one OU path is set.

## Reset message {#reset-message}
- **Opened from:** Reset message on a source row. Dialog (needs `sso`).
- **Purpose:** The text shown on the hosted login form in place of a self-service password reset for users of this source. Local users are not affected.
  | Field | Editable | Meaning |
  |---|---|---|
  | Message | Yes | Free text shown to users who ask to reset their password for this source. Empty uses the default. |

## Reset a source {#source-reset}
Clears this source's cached users and groups after you confirm. Run a sync to fill it again. AD is not changed.
