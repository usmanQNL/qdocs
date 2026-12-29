# Update and back up

## Update

The Admin UI shows when a newer release is out (**Settings**, License and updates). From there an installed copy
can prepare the update, which downloads it, checks it and writes a database backup before anything is replaced.
You can also download the new installer or packages from the
[releases page](https://github.com/usmanQNL/quelldap-releases/releases) and install them over the old version.
Update the API and the Admin UI to the same release.

Turn the update check off on the Settings page for servers with no internet access.

## Back up

The **Backup** page makes one encrypted file with everything below, on a schedule or on demand. See [Backup](../admin/backup.md) and [Recover on a new machine](recover-new-machine.md).

If you copy the files by hand, keep these together, off the server:

- The database. With SQLite this is the `.db` file in the data folder; stop the service before you copy it.
  With PostgreSQL, MySQL or MariaDB, use your database's own backup tools.
- The settings file (`.env`), or at least `QUELLDAP_SECRET_KEY`. Without that key the stored directory passwords
  cannot be read after a restore.
- Your licence file.

A backup contains your directory, so keep it private. Test a restore on a spare server now and then.
