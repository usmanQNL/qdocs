# Connect your apps

Register each app under **Client apps** in the Admin UI. It gets a client ID (`qdl_...`) and a client secret
(`qds_...`, shown once). Then pick how the app uses <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>.

| You want | Use |
| --- | --- |
| Users to sign in, in React, Python, Node or Rust | [Signed-in user in four languages](signed-in-user.md) |
| Standard single sign-on | [OpenID Connect](oidc.md) or [SAML](saml.md) |
| Sign-in without OIDC or SAML | [Hosted login form](login-form.md) |
| The sign-in form inside your own page | [Embedded form](embedded-login.md) or [your own form](custom-login.md) |
| To look up users, groups and permissions | [API guide](api-guide.md) |
| Groups or projects your app creates for its users | [Teams](teams.md) |
| An app that only speaks LDAP | [LDAP directory](../guide/ldap-directory.md) |
| An AI agent to set an app up | [MCP server](mcp.md) |

The examples described in these pages are in the examples zip on the
[releases page](https://github.com/usmanQNL/quelldap-releases/releases). Folder names such as
`examples/login-form` refer to that zip.
