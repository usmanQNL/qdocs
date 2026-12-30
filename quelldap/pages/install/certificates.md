# Certificates without OpenSSL

Windows machines here have no `openssl`. The steps below use PowerShell or Python (3.11+, with `cryptography` installed: `py -m pip install cryptography`).

## Get a directory's CA (LDAPS server)

The easiest route is the Admin UI: on the Sources page, open the source, click **Fetch certificate from server**, check the SHA-256 against the domain controller, then **Save as this source's CA**. The certificate the server presents is the one saved.

To inspect it yourself with PowerShell (prints the subject, issuer and fingerprint of the certificate the server sends):

```powershell
$tcp = New-Object System.Net.Sockets.TcpClient("dc01.corp.example.com", 636)
$ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false, { $true })
$ssl.AuthenticateAsClient("dc01.corp.example.com")
$cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($ssl.RemoteCertificate)
"Subject: " + $cert.Subject
"Issuer:  " + $cert.Issuer
"SHA-256: " + (Get-FileHash -InputStream ([IO.MemoryStream]::new($cert.RawData)) -Algorithm SHA256).Hash
$ssl.Dispose(); $tcp.Dispose()
```

Save the same certificate as PEM with Python:

```powershell
py -c "import ssl; print(ssl.get_server_certificate(('dc01.corp.example.com', 636)))" | Out-File -Encoding ascii C:\certs\corp-dc01.crt
```

Use the CA that issued the DCs (for example your AD Certificate Services root) when you have it. A domain controller's own certificate works only while it is the one presented.

## Create <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s own listener certificate

In the Admin UI, Settings, LDAP listener: enter the host names connectors will use and click **Generate**, or upload your own certificate and key. Then **Download** the certificate and install it as trusted on each connector. Restart <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> afterwards.

To make one yourself with Python, for example to reuse across servers:

```powershell
py -m app.certs ca
py -m app.certs server --host dir.corp.example.com --host localhost
```

Run these in `backend\` (they write into `certs\`). Install `certs\ca.crt` on the connectors.

## Check a PEM file

```powershell
py -c "from cryptography import x509; c=x509.load_pem_x509_certificate(open(r'C:\certs\quelldap-ldap-ca.crt','rb').read()); print(c.subject, c.not_valid_after_utc)"
```
