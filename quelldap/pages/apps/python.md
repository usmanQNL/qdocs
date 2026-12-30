# quelldap

Python helpers for apps that sign users in through [<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>](https://docs.pigeonholes.dev/quelldap/). One package,
three parts:

- **Sign-in** (`LoggedInUser`): the server side of sign-in. Builds the sign-in URL, checks the return, and opens the
  embedded login token. The user comes back as a plain dict.
- **Navbar** (`render_navbar`): a server-rendered, unstyled navbar with the same sections and account menu as the
  `@pigeonholes/quelldap` `<Navbar>`.
- **Client calls** (`QuellDAPClient`): search people, list departments, follow directory changes, and read the org
  chart for the signed-in person. Each call goes to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> with the app's own token, which stays on your server.

No web framework is required. The examples in `examples/loggedin-user/python` use FastAPI.

## Contents

1. [Install](#install)
2. [Set up the client app in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>](#set-up-the-client-app-in-quelldap)
3. [Sign-in](#sign-in)
4. [Sessions](#sessions)
5. [The navbar](#the-navbar)
6. [Client calls](#client-calls)
7. [Directory changes](#directory-changes)
8. [The org chart](#the-org-chart)
9. [Error handling](#error-handling)
10. [A full minimal app](#a-full-minimal-app)
11. [Versioning and licence](#versioning-and-licence)

## Install

```sh
pip install quelldap
```

Python 3.11 or newer. The package installs `httpx`, `PyJWT` and `cryptography`. Extras: `quelldap[fastapi]` for the
ready-made routes, `quelldap[database]` (SQLAlchemy 2) for stored sessions, or both: `quelldap[fastapi,database]`.

## Set up the client app in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>

In the <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> Admin UI, open **Client Apps** and register the app:

| Setting | Value for a local sample on port 5001 |
| --- | --- |
| Type | OIDC client |
| Scopes | `openid profile email groups` |
| Return URL | `http://localhost:5001/auth/callback` (every example uses `/auth/callback`) |
| Embedding origins | `http://localhost:5001` |
| Launch URL | `http://localhost:5001/` |
| Show in navbar | on |
| Directory scope | "Search and read users, groups and departments" (for search and departments) |
| Org chart scope | "Read the org chart" (for the org chart) |

Put these in your environment (for example in a `.env` file you keep out of git):

| Variable | What it is |
| --- | --- |
| `QUELLDAP_URL` | Where <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> runs, e.g. `https://auth.example.com` |
| `QUELLDAP_CLIENT_ID` | The client ID, `qdl_...` |
| `QUELLDAP_CLIENT_SECRET` | The client secret. Server only |
| `QUELLDAP_LOGIN_KEY` | Only for the embedded login form. Leave it out otherwise |

**Licence:** sign-in needs the `sso` feature, which is on the Business tier and above. The navbar
and its account menu need nothing more. App tiles for your own apps and the embedded login form need
`custom-login-form-and-navbar` (Premium and above); below that the navbar shows no tiles for them. QuellGather's
tile needs only `quellgather-support` (Business and above). Search, departments and
directory changes work on every tier. The org chart needs the `org-chart` feature (Premium and above). Without it the org chart call fails with a 403 from <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>, and `org_chart` raises `SignInError`.

## Sign-in

```python
from quelldap import LoggedInUser

auth = LoggedInUser(
    quelldap_url="https://auth.example.com",
    client_id="qdl_...",
    client_secret="qds_...",
    redirect_uri="https://myapp.example/auth/callback",
    login_key_b64u=None,              # QUELLDAP_LOGIN_KEY, only for the embedded form
)

# Start: redirect the browser to the URL. Keep `pending` in the person's server session.
url, pending = auth.start_sign_in(return_to="/dashboard")
# silent=True asks QuellDAP to sign them in only if their central session already exists.
url, pending = auth.start_sign_in(return_to="/dashboard", silent=True)

# Callback: exchange the code. Raises SignInError if the state, nonce or token is wrong.
user = auth.finish_sign_in(code, state, pending)
```

`start_sign_in` returns the URL and a `pending` object that holds the state, nonce and PKCE verifier. Keep it in
your server session and pass it back at the callback.

For the embedded login form (<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s `<quelldap-login>` element), use `open_login_token(token, state, expected_state)`.
It checks the token's signature, age and state, and that it was not used before. It returns the same user dict.

`auth.app_token()` returns the app's own token (client credentials). Your app never gives it to the browser.

**The user dict** has `id`, `name`, `email`, `username`, `groups` (each with `id`, `name`, `source` of
`"directory"` or `"local"`, and `attributes`), `permissions` (upper-case words), and `attributes`. Keep it in your server-side session.
Never put it in a cookie the browser can read.

Store your app's per-group settings by the group's `id` (`ad:<guid>` or `custom:7`). It stays the same when the group is
renamed. It is `None` when an older <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> does not send it.

## Sessions

`install_loggedin_user` (FastAPI) keeps each person's session on your server and gives the browser only a random ID in an
HttpOnly cookie. By default sessions are in memory: a restart signs everyone out, and a second worker process does not
see them. For anything but development, keep them in your database:

```python
from quelldap.fastapi import current_user, install_loggedin_user
from quelldap.sessions import DatabaseSessionStore

store = DatabaseSessionStore("postgresql+psycopg://app:secret@db/app")   # a URL, or your own SQLAlchemy engine
auth = install_loggedin_user(app, ..., session_store=store)

user = current_user(request)      # in your own routes: the user dict, or None
store.end_user(user["id"])        # end every session of one person; returns how many
```

- Install your database's driver too (`psycopg`, `pymysql`, ...). SQLite needs none.
- The table is `quelldap_sessions` (`table_name=` changes it). It is made at first use. If you run migrations yourself,
  pass `metadata=` to add the table to your own metadata, and `create_table=False`.
- Sessions end 12 hours after sign-in (`ttl=` in seconds). Old rows are removed now and then.
- Only a hash of the session ID is stored, so a copy of the table cannot be used to sign in. The table does hold names, emails and
  groups, so protect it like the rest of your user data.
- For another place, such as Redis, write a class with the four methods of `quelldap.sessions.SessionStore`.

## The navbar

```python
from quelldap import render_navbar

html = render_navbar(
    user={"name": "Jane", "username": "jane"},     # None when signed out
    apps=[{"id": 1, "name": "Reports", "logo": None, "launchUrl": "https://reports.example/"}],
    account={"local": True, "photoUrl": None},        # from /auth/apps/account
    brand="<b>My app</b>",                            # trusted markup; the rest is escaped
    quelldap_url="https://auth.example.com",
    return_to="https://myapp.example/dashboard",      # this page; profile and password send people back here
    settings_href="https://auth.example.com/account",
    quelldap_version="0.1.0",
    photo_href="/auth/apps/photo",
    sign_in_href="/auth/login",
    sign_out_action="/auth/sign-out",
    class_name="site-nav",
)
```

Parameters:

| Parameter | What it does |
| --- | --- |
| `user` | The signed-in person (a dict), or `None` to show a sign-in link. |
| `apps` | The app tiles: `id`, `name`, `logo` (URL or `None`), `launchUrl`. |
| `account` | Account links from `/auth/apps/account`: `local`, `profileUrl`, `passwordUrl`, `photoUrl`. |
| `brand` | Trusted HTML at the start of the bar. Escape anything from a user yourself. |
| `quelldap_url`, `return_to` | Local users' profile and password pages. `return_to` sends them back to this page. |
| `photo_href` | Where the avatar photo comes from, when the person has one. |
| `settings_href` | The person's own account page. Adds a Settings link. |
| `quelldap_version` | Shown in the About text. |
| `sign_in_href` | The sign-in link when signed out. Default `/auth/login`. |
| `sign_out_action` | The sign-out form's action. Default `/auth/sign-out`. |
| `class_name` | Class on the `<nav>`. |

Insert the result with your template engine's "safe" or "unescaped" filter. Everything except `brand` is escaped.

The account menu (round avatar) has the name, **Profile**, **Password reset** and **Sign out**. Sign-out is a form POST,
so your app needs the `sign_out_action` route. Signed out, the navbar shows a sign-in link.

**Theming.** The markup has no styles. Style it with your own CSS and these hooks:

| Hook | Part |
| --- | --- |
| `data-quelldap-navbar` | the `<nav>` |
| `data-quelldap-brand` | brand |
| `data-quelldap-apps`, `data-quelldap-tiles`, `data-quelldap-tile` | app tiles (the name is the tooltip) |
| `data-quelldap-account` | account area |
| `data-quelldap-avatar`, `data-quelldap-menu`, `data-quelldap-account-menu` | avatar and menu |
| `data-quelldap-signin`, `data-quelldap-signout` | sign-in and sign-out |
| `data-quelldap-about` | About text |
| `data-quelldap-theme-toggle` | a theme button. The package renders it; your own script must make it work |

Apps without a logo show the <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> mark from `/static/quelldap-mark.svg` and `/static/quelldap-mark-dark.svg`.
Copy both from `examples/loggedin-user/python/static/` into your app's static folder.

## Client calls

```python
from quelldap import LoggedInUser, QuellDAPClient

auth = LoggedInUser(...)          # the same object that signs people in
client = QuellDAPClient(auth)

people = client.search_people("ali", department="Finance", limit=10)
depts = client.list_departments("fin", limit=50)
sales = client.get_department("dept:5")                 # by ID or name; None when there is none
chart = client.org_chart(user, depth=1)                 # user = the dict from sign-in
other = client.org_chart(user, depth=2, start="ana@example.com")
```

- `search_people(q, *, department=None, limit=10)`: users whose name, sign-in name, email, title, department or
  manager match `q`. Returns a list of user summaries.
- `list_departments(q=None, limit=50)`: departments of enabled users, each with `id`, `name`, `description`, `owner`
  and `userCount`. Store the `id`: it survives a rename.
- `get_department(ident)`: one of them, or `None`.
- `changes(since=None, *, types=None, limit=500)`: see [Directory changes](#directory-changes).
- `org_chart(user, *, depth=1, start=None)`: the chart around `start` (an id or email), or around `user`. Returns `None`
  when the person is not in the chart. See the next section.

The calls use the app's token. The scope is "Search and read users, groups and departments", and "Read the org
chart" for `org_chart`.

## Directory changes

An app that keeps its own data about people should follow <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>, so a person who leaves loses access within a minute:

```python
from quelldap import CursorExpired, QuellDAPClient

def follow(client, store, cursor):
    """Run about once a minute. Returns the cursor to save for the next run (None: load everything)."""
    while True:
        try:
            page = client.changes(cursor)
        except CursorExpired:
            return None                      # the next run loads everything; then remove what did not come
        for item in page["items"]:
            if item["type"] == "user" and item["status"] != "active":
                store.end_user(item["id"])   # disabled, expired or deleted
            save(item)                       # your own copy; the same item can come twice
        cursor = page["cursor"]
        if not page["hasMore"]:
            return cursor
```

Item types are `user`, `group`, `department` and `membership`. `change` is `upsert` or `delete`, and `data` holds the
object. Fields: section 7 of <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s `docs/API.md`.

## The org chart

**Email.** <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> can send email for your app, so your app holds no mail server keys. On Client apps tick "Send email
through <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> to people in the directory" (and, only if needed, the outside-addresses box). Needs the `app-email`
feature (Business and above).

```python
sent = client.send_email("ana@example.com", "Leave approved", "Your leave is approved.")
client.email_status(sent[0]["id"])["status"]            # "queued", "sent" or "failed"
```

Call it only from your own server code, never from a route that lets the browser choose the recipient or the text.

`org_chart` returns one flat list, parents before children:

```json
{
  "nodes": [
    {
      "id": "guid-1", "managerId": null, "depth": 0, "reportCount": 2,
      "displayName": "Ada Lovelace", "mail": "ada@example.com", "title": "Director",
      "managerDn": null, "hasPhoto": false, "phone": "+1 555 0100"
    }
  ],
  "excludedIgnored": 3,
  "generatedAt": "2026-12-18T13:00:00Z",
  "start": "guid-1",
  "depth": 1
}
```

- Each node has `id`, `managerId` (`None` at the top), `depth` (0 at the top) and `reportCount`, plus the person's
  summary (`displayName`, `mail`, `sAMAccountName`, `department`, and the rest of the user summary), `title`, `managerDn`, `hasPhoto` and `phone`.
- `excludedIgnored` is how many disabled accounts were left out. Their reports move to the top.
- `start` and `depth` echo the request.
- Build a tree by following `managerId`. Each `depth` is one level below its manager.

## Error handling

- `SignInError` is raised by `LoggedInUser` and `QuellDAPClient`. It covers a bad state or nonce, a failed token
  exchange, and a refused scope (<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> answers with a non-200 status). If <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> cannot be reached at all, httpx raises its own connection error.
- `search_people` and `list_departments` raise `SignInError` when <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> refuses the call. Map it to a 502 in
  your routes, as the example routes do.
- `SignInError.status` is the HTTP status <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> answered with, when there was one.
- `changes` raises `CursorExpired` (a `SignInError`) when the cursor can no longer be used. Call it again with no cursor.
- `org_chart` returns `None` when <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> answers 404 (the person is not in the chart). Any other failure raises
  `SignInError`.
- An unsigned-in request should get a 401 from your own routes. Do not call <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> for it.

## A full minimal app

A FastAPI app with the sign-in routes, a navbar, and an org chart page. Install the extras with
`pip install "quelldap[fastapi,database]"`. `install_loggedin_user` mounts the `/auth` routes that the navbar and client calls use.

`server.py`:

```python
import os
from fastapi import FastAPI, Request
from fastapi.responses import HTMLResponse, JSONResponse
from quelldap import QuellDAPClient, render_navbar
from quelldap.fastapi import current_user, install_loggedin_user
from quelldap.sessions import DatabaseSessionStore

QUELLDAP_URL = os.environ["QUELLDAP_URL"]
app = FastAPI()
auth = install_loggedin_user(
    app,
    quelldap_url=QUELLDAP_URL,
    client_id=os.environ["QUELLDAP_CLIENT_ID"],
    client_secret=os.environ["QUELLDAP_CLIENT_SECRET"],
    redirect_uri="http://localhost:5001/auth/callback",
    login_key_b64u=os.environ.get("QUELLDAP_LOGIN_KEY"),
    session_store=DatabaseSessionStore("sqlite:///sessions.db"),
)


@app.get("/", response_class=HTMLResponse)
def home(request: Request):
    user = current_user(request)
    nav = render_navbar(
        user,
        brand="<b>My app</b>",
        quelldap_url=QUELLDAP_URL,
        return_to=str(request.url),
        settings_href=f"{QUELLDAP_URL}/account",
        quelldap_version="0.1.0",
    )
    body = f"<h1>Hello, {user['name']}</h1>" if user else "<h1>Please sign in</h1>"
    return f"<!doctype html><html><body>{nav}<main>{body}</main></body></html>"


@app.get("/org", response_class=JSONResponse)
def org(request: Request):
    user = current_user(request)
    if not user:
        return JSONResponse({"error": "not_signed_in"}, status_code=401)
    chart = QuellDAPClient(auth).org_chart(user, depth=1)
    return chart or {"nodes": []}
```

Run it with `uvicorn server:app --port 5001`. Sign-in starts at `/auth/login`, and the navbar's Sign in link goes there.

## Versioning and licence

Semantic versioning. 0.3.1 is a security release; upgrade to it. 0.3.0 adds `send_email` and `email_status`. 0.2.0 adds stored sessions, `current_user`, group IDs, `get_department` and `changes`. Code written for
0.1.0 keeps working. Before 1.0, a minor version may change the markup. The data hooks are kept.

Apache-2.0. See `LICENSE`.
