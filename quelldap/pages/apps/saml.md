# SAML 2.0 samples (service provider)

Small SAML 2.0 service providers for <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>, used by the automated SAML tests (`tests/e2e/saml.e2e.cjs`).
Each sample does the same thing: it sends the browser to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> to sign in, checks the signed
response, and shows the attributes it received.

| Sample | Folder | Port | Entity ID | ACS URL |
| --- | --- | --- | --- | --- |
| Python (Flask, lxml, cryptography) | `python/` | **4001** | `http://localhost:4001/saml` | `http://localhost:4001/auth/callback` |
| Node.js 22+ (xml-crypto, @xmldom/xmldom) | `nodejs/` | **4002** | `http://localhost:4002/saml` | `http://localhost:4002/auth/callback` |

Register each sample in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> (Admin UI, Endpoints page, SAML card) with its entity ID and ACS URL.
Each sample needs its own app, because an entity ID belongs to one app only.

## Run

- Python: `./run.sh -r python` (Linux/macOS) or `run.bat -r python` (Windows), from `python/`.
- Node: `./run.sh -r node` or `run.bat -r node`, from `nodejs/`.

The first run creates `.env` from `.env.example` and stops. Set `QUELLDAP_URL` to your <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> address, then run again.

## Settings

| Setting | Meaning |
| --- | --- |
| `QUELLDAP_URL` | Where <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> runs. The sample reads its metadata from `/api/saml/metadata`. |
| `QUELLDAP_SAML_ENTITY_ID`, `QUELLDAP_SAML_ACS_URL` | Must match the values registered in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. |
| `PORT` | Port to listen on (4001 Python, 4002 Node by default). |
| `HOST` | Optional. Python: empty picks `::` (IPv6 and IPv4), or `0.0.0.0` when IPv6 is not available. Node: empty listens on every address the system uses by default. |
| `QUELLDAP_CA_FILE` | Python only: CA file for a private HTTPS certificate. Node: set `NODE_EXTRA_CA_CERTS` to the same file in the environment instead. |

## What the sample checks

Status code, destination (the ACS URL), `InResponseTo` (the request it sent), issuer, the signature on the
assertion (against the certificates in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s metadata, so keys can rotate), the digest (the assertion
is unchanged), the time window, the audience and the recipient. `/logout` clears the sample's own session.

The Python sample uses lxml and cryptography, not pysaml2, so it needs no xmlsec1 system library.
The Node sample needs no native build; it installs its two dependencies with `npm install`.

## Running the automated test

```
QUELLDAP_E2E_UI=<QuellDAP address> QUELLDAP_E2E_KEY=<admin key> QUELLDAP_E2E_USER=<user> QUELLDAP_E2E_PASSWORD=<password> node tests/e2e/saml.e2e.cjs
```

For the Node sample, also set `QUELLDAP_E2E_SAMPLE=http://localhost:4002` and `QUELLDAP_E2E_APP_NAME="SAML sample (Node)"`.
The script registers the app for the sample, then runs five checks. Run it twice to confirm it still passes on a second run.
