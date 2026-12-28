# Download and install

Downloads are on the [releases page](https://github.com/usmanQNL/quelldap-releases/releases).

| Role | Windows | Linux (.deb or .rpm) |
| --- | --- | --- |
| Full: API and Admin UI on one server | the installer, role **Full** | `quelldap` (installs the two below) |
| API only | the installer, role **Backend** | `quelldap-api` |
| Admin UI and LDAP listener only | the installer, role **Frontend** | `quelldap-ui` |

The examples come as a separate zip, `QuellDAP-examples-<version>.zip`, on the same page.
The UI and the API must come from the same release.

## Windows

1. Run `quelldap-<version>-windows-x64-setup.exe` and pick the role.
2. The installer registers and starts the services `quelldap-api` and `quelldap-ui`.
3. Settings are in `C:\ProgramData\QuellDAP\.env` (API) and `C:\ProgramData\QuellDAP\ui.env` (Admin UI).
4. Only administrators and the services can open `C:\ProgramData\QuellDAP`, so edit these files from an elevated editor.

## Linux

1. Install the packages for the role with your package manager. For a full install, give all three files at once,
   for example `sudo apt install ./quelldap*.deb` or `sudo dnf install ./quelldap*.rpm`.
2. Review `/etc/quelldap/.env` (API) and `/etc/quelldap/ui.env` (Admin UI).
3. Start the services: `sudo systemctl start quelldap-api quelldap-ui`.

On separate servers, follow [Split deployment](split-deployment.md).

## Next

[First run and admin sign-in](first-run.md), then [HTTPS certificates](certificates.md) and
[Directory sources](../admin/sources.md).
