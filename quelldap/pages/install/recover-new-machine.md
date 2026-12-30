# Recover on a new machine

Use this when the server is lost or cannot start, and you need <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> back on another machine from a backup file.
You need the backup file (`quelldap-backup-….qdb`) and its passphrase. Use the same <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> version that wrote it.

## Steps

1. **Install the same <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> version** on the new machine. The [Check a backup file](../admin/backup.md#backup-check)
   screen on the old server shows the version that wrote a file, and step 4 below shows it too.
2. **Copy the backup file** to the new machine. Keep the passphrase separate from the file.
3. **Stop <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>** on the new machine if it is running. Open a terminal in the backend folder.
4. **Check the file** (changes nothing):

   ```bash
   python -m app.backup inspect-bundle quelldap-backup-20261229-023000.qdb
   ```

   It prints what the file holds and `"canRestore": true` when it can be restored here. If it prints
   `"canRestore": false`, read the `problems` entry: usually the <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> version is different.
5. **Restore**, with the config files and certificate files too:

   ```bash
   python -m app.backup restore-bundle quelldap-backup-20261229-023000.qdb --replace --with-config
   ```

   Type the passphrase when asked, or set `QUELLDAP_BACKUP_PASSPHRASE` for a script. The command checks the passphrase, the
   file, the version and the secret key first. If any check fails, nothing is written. `--replace` empties the new install's
   database first, which is needed on a new install. `--with-config` writes the `.env` (with the secret key), the licence
   files and the HTTPS certificate and key files into this machine's data folder, and points the settings at them. Any file
   it replaces is kept beside it as `.bak-<time>`.
6. **Start <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>** and sign in with an admin account from the backup.
7. **Check the licence.** A licence is tied to the machine it was first used on. If the new machine has a different host
   name or OS machine ID, the licensing server must allow the new fingerprint before paid features work again. Ask the licence
   issuer to allow it, then restart <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>.
8. **Run a Full sync** on the Sources page and check that a sign-in works.

## What the file does not hold

- **Your backup schedule and standby settings** are not in the file. Set them again on the Backup page of the new server.
- **Your reverse proxy, firewall and DNS** are not part of <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. Point them at the new machine.

## If the secret key is missing

The stored directory passwords and certificate keys are encrypted with the secret key. Without it the restore stops before
writing anything: "The secret key does not open the stored secrets". If you have no copy of the key, the directory sources
must be entered again and the certificates uploaded again.

## Keep a second machine ready (standby) {#standby-prepare}

A standby machine restores the newest backup from the main server's folder every hour, so a takeover needs only a few
clicks. It needs the Business licence feature.

First give the standby the main server's secret key: follow steps 1 to 6 above on the standby, using a backup from the main
server. `--with-config` also copies the main server's `.env`, so afterwards check its port and UI server key, and give the
standby's UI server the same UI server key. Then set it up on the Backup page: choose **A standby**, the folder the main server
writes to, and the passphrase. To take over, open the Backup page on the standby, choose **Take over as the active server** and
type TAKEOVER. Then point DNS and the apps at the standby. Expect up to an hour of changes to be missing, plus any made on the
old server after its last backup.

## Test it

Restore a backup onto a spare machine once a quarter. It takes a few minutes and shows that the file and the passphrase work.
