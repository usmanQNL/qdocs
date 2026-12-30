# <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> MCP server

Lets an AI agent (Claude Code, Claude Desktop, any MCP client) set up an app on a live <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>
instance: register the app, write its credentials into the project's `.env`, create access sets
and local groups, and look up users, groups, departments and the org chart.

It is free on every tier and runs on your machine over stdio.

## Safety

- It signs in with a **setup token**, not an admin key. Create one in the Admin UI under
  **Setup tokens**: a name, an access level (read only, or set up apps) and 1 to 90 days.
- A setup token can read and set up apps, access sets and local groups. It **cannot delete
  anything, rotate secrets, issue certificates, or reach admin accounts, sources, settings or other
  tokens**. The server enforces this, not the agent.
- The app's client secret is written only to the `.env` file you name (mode 600). It is never
  returned to the agent. Existing values in the file are not replaced unless you ask.
- Every write tool takes `dry_run=true` to show what it would send.

## Install and connect

```
pip install ./mcp          # or: uv tool install ./mcp
```

Claude Code:

```
claude mcp add quelldap -e QUELLDAP_URL=https://quelldap.example.com -e QUELLDAP_SETUP_TOKEN=qdm_... -- quelldap-mcp
```

Settings (environment):

| Name | Meaning |
|---|---|
| `QUELLDAP_URL` | The <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> API address. Also written to the app's `.env` as `QUELLDAP_URL`. |
| `QUELLDAP_SETUP_TOKEN` | A setup token (`qdm_...`). |
| `QUELLDAP_VERIFY_TLS` | `true` (default), `false`, or the path of a CA bundle for a private CA. |

## Tools

Look: `list_client_apps`, `get_client_app`, `list_access_sets`, `search_users`, `search_groups`,
`list_departments`, `check_membership`, `get_org_chart`.

Set up: `register_client_app`, `update_client_app`, `create_access_set`, `update_access_set`,
`attach_access_sets`, `create_local_group`, `add_group_members`, `set_app_group_values`,
`set_app_attributes`.

## Develop

```
pip install -e "./mcp[dev]" && pytest mcp
```
