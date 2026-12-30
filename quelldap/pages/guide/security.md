# Connection security

Three layers protect what travels between apps, <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> and AD.

### HTTPS only

<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> refuses plain HTTP with `403` and sends HSTS on every HTTPS response.
Either let it serve TLS itself on port 443. Set the certificate and key on the Settings page
of the Admin UI (HTTPS certificate): upload your CA-issued certificate (include intermediates)
and key, or generate a self-signed one. The first start makes a self-signed certificate if
none is set. `.env` keeps the port:

```
QUELLDAP_PORT=443
```

then `python -m app` (TLS 1.2 or newer). `QUELLDAP_TLS_CERT_FILE` / `QUELLDAP_TLS_KEY_FILE` in
`.env` are the first-run default and are used until a certificate is saved in the Admin UI. Or put it behind IIS, nginx or a load
balancer that terminates TLS, list that proxy's address under
**Settings → Network and HTTPS** (trusted proxies), and <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> listens on 127.0.0.1 and believes
only that proxy's `X-Forwarded-Proto`. `python -m app` will not start without a
certificate or a trusted proxy; `QUELLDAP_ALLOW_HTTP=true` is for development.

The connection to AD must be encrypted too: `ldaps://` (or StartTLS) with
certificate checks on. A plain `ldap://` server is refused unless you set
`QUELLDAP_ALLOW_INSECURE_LDAP=true`. **Settings → Connection security** shows
all of this.

### Encrypted passwords

`/api/auth/validate` refuses plain passwords by default. Apps fetch
`GET /api/auth/public-key` and send `password_jwe`: the password encrypted as a
compact JWE (RSA-OAEP-256 + A256GCM) carrying `{password, nonce, iat, username}`.
<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> decrypts it in memory and rejects it if it is older than 60 seconds,
its nonce was used before, or it was made for another username, so a captured
request can't be replayed, and proxies or request logs never see the password.
The key pair lives in `data/keys/` (owner-only), is replaced every 30 days, and
the previous key keeps working for one more period. The Python client and the
admin UI do this automatically; any JOSE library (e.g. `jose` in Node,
`jose-jwt` in .NET) can produce the envelope. Turn plain passwords back on only
while an old app is being updated (**Settings → Password checks**).

### Client certificates (mutual TLS)

For server-to-server apps, register the app's certificate in **Client apps →
Certificate** and turn on **Require a client certificate**. From then on its
secret and tokens only work over a TLS connection presenting that certificate,
and each token is bound to the certificate it was issued over (as in RFC 8705),
so a leaked secret or token is useless on its own.

- Serving TLS directly: set the CA file under **Settings → Client certificates**
  to the CA that issues app certificates. Certificates are optional at the TLS level, so
  browsers still reach the admin UI; the requirement is enforced per app.
- Behind a proxy: let the proxy verify client certificates and forward them
  URL-encoded in `X-Client-Cert` (nginx: `proxy_set_header X-Client-Cert
  $ssl_client_escaped_cert;`). Only listed trusted proxies are believed.
- No PKI handy? `python -m app.certs ca` and `python -m app.certs client --name
  "HR portal"` make a CA and app certificates. The app sets
  `QUELLDAP_CLIENT_CERT` and `QUELLDAP_CLIENT_KEY` for the Python client.

## Security notes

- The database contains your directory (for SQLite, the file). It is created with owner-only
  permissions; keep it on an encrypted disk, or swap in SQLCipher if you need
  encryption at rest.
- Use a read-only service account for syncing.
- `/api/auth/validate` rejects empty passwords (which AD would treat as an
  anonymous bind) and stops forwarding attempts for an account after 5
  failures in 5 minutes, so a misbehaving app can't lock users out.
- The admin key is held in the browser's session storage only.
