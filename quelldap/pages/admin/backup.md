# Backup {#backup}

One encrypted file holds what a server needs to come back: the database, the `.env` with the secret key, the licence
files, and the HTTPS certificate and key files.

## Back up now {#backup-now}
- **Route:** `/backup`
- Write a new file to the backup folder now. Uses the stored passphrase, or type one for this run.

## Schedule {#backup-schedule}
- Turn on **Back up on this schedule**, then choose **Once a night** (at the time you set, server time) or **Every hour**.
- Pick a folder on another machine (a network share) so a dead server does not take its backups with it.
- Set a passphrase. It is stored encrypted so scheduled runs need no one to type it. Write it down somewhere other than the
  backup folder. Without it, no backup can be opened.
- A failed run shows on this page and in the activity log, and is emailed to the alert recipients set under Settings, Alerts
  (turn on Send alerts there). This works on every licence.

## Backup files {#backup-files}
- The files in the backup folder, newest first. File names look like `quelldap-backup-20261229-023000.qdb`.

## Check a backup file {#backup-check}
- Choose a file and enter its passphrase. The page says whether the file can be restored on this server, what version
  wrote it, and anything that blocks it. Nothing is changed.

## Restore {#backup-restore}
- Choose a backup file, enter its passphrase, and click **Restore this file**. Type RESTORE in the dialog to continue.
- Before anything changes, QuellDAP checks the passphrase, the version, and that the secret key opens the stored secrets.
  It then saves the current data as a new file in the backup folder. If that save fails, nothing is restored.
- The port, the HTTPS certificate settings, the runtime settings and the backup schedule of this machine are kept.
- A file made with a different secret key is refused here. Restore that one from the command line, as described in
  [Recover on a new machine](../install/recover-new-machine.md).

## Standby {#backup-standby}
- A standby machine restores the newest backup from the main server's folder every hour. It needs a licence with the
  standby feature (Business and above).
- Set the folder, the main server's passphrase, and how many hours without a new backup before you are warned.
- **Restore the newest backup now** runs the restore at once.
- **Take over as the active server** stops the restores and makes this machine the active server. Type TAKEOVER to confirm.
  Changes made on the old server after its last backup are not here. Point DNS and the apps at this machine yourself, then
  set a backup schedule.
- Do not use a standby for sign-in until you take over. Its data is a copy and the next restore replaces it.
