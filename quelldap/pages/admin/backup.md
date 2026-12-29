# Backup {#backup}

One encrypted file holds everything a server needs to come back: the database, the `.env` with the secret key,
and the licence files. Certificates are inside the database, encrypted with the secret key, so they are in the file too.

## Back up now {#backup-now}
- **Route:** `/backup`
- Write a new file to the backup folder now. Uses the stored passphrase, or type one for this run.

## Nightly schedule {#backup-schedule}
- Turn on **Back up every night**, set the time (server time), the folder and how many files to keep.
- Pick a folder on another machine (a network share) so a dead server does not take its backups with it.
- Set a passphrase. It is stored encrypted so scheduled runs need no one to type it. Write it down somewhere
  other than the backup folder. Without it, no backup can be opened.
- A failed run shows on this page and in the activity log. It is also emailed to the alert recipients set under Settings, Alerts (turn on Send alerts there). This works on every licence.

## Backup files {#backup-files}
- The files in the backup folder, newest first. File names look like `quelldap-backup-20261229-023000.qdb`.

## Check a backup file {#backup-check}
- Choose a file and enter its passphrase. The page says whether the file can be restored on this server, what
  version wrote it, and anything that blocks it. Nothing is changed.

## Restore {#backup-restore}
- Restoring replaces the database, so it is done from the command line with QuellDAP stopped. The steps are in
  [Recover on a new machine](../install/recover-new-machine.md).
