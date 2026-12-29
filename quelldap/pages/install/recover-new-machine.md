# Recover on a new machine

Use this when the server is lost or cannot start, and you need QuellDAP back on another machine from a backup file.
You need three things: the backup file (`quelldap-backup-….qdb`), its passphrase, and the same QuellDAP version
that wrote it (the file tells you which one, see the check below).

## Steps

1. **Install the same QuellDAP version** on the new machine. The [Check a backup file](../admin/backup.md#backup-check)
   screen shows the version that wrote a file, and step 4 below shows it too.
2. **Copy the backup file** to the new machine. Keep the passphrase separate from the file.
3. **Stop QuellDAP** on the new machine if it is running. Open a terminal in the backend folder.
4. **Check the file** (changes nothing):

   ```bash
   python -m app.backup inspect-bundle quelldap-backup-20261229-023000.qdb
   ```

   It prints what the file holds and `"canRestore": true` when it can be restored here. If it prints
   `"canRestore": false`, read the `problems` entry: usually the QuellDAP version is different.
5. **Restore**, with the config files too:

   ```bash
   python -m app.backup restore-bundle quelldap-backup-20261229-023000.qdb --replace --with-config
   ```

   Type the passphrase when asked, or set `QUELLDAP_BACKUP_PASSPHRASE` for a script.
   The command checks the passphrase, the file, the version and the secret key first. If any check fails, nothing is
   written. `--replace` empties the new install's database first, which is needed on a new install.
   `--with-config` writes the `.env` (with the secret key) and the licence files from the backup. Any file it replaces
   is kept beside it as `.bak-<time>`.
6. **Start QuellDAP** and sign in with an admin account from the backup.
7. **Check the licence.** A licence is tied to the machine it was first used on. If the new machine has a different
   host name or OS machine ID, the licensing server must allow the new fingerprint before paid features work again.
   Ask the licence issuer to allow it, then restart QuellDAP.
8. **Run a Full sync** on the Sources page and check that a sign-in works.

## What the file does not hold

- **Your HTTPS certificate files** are inside the database, so they come back. If you keep copies elsewhere, keep them too.
- **Your backup schedule** is not in the file. Set it again on the Backup page of the new server.
- **Your reverse proxy, firewall and DNS** are not part of QuellDAP. Point them at the new machine.

## If the secret key is missing

The stored directory passwords and certificate keys are encrypted with the secret key. Without it the restore stops
before writing anything: "The secret key does not open the stored secrets". Then restore without `--with-config`, only
after you have set the old `QUELLDAP_SECRET_KEY` in the environment. If you have no copy of the key, the sources must
be entered again and the certificates uploaded again.

## Test it

Restore a backup onto a spare machine once a quarter. It takes a few minutes and shows that the file and the passphrase work.
