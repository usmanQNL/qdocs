# @pigeonholes/quelldap

Typed React components that sign users in through [<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>](https://docs.pigeonholes.dev/quelldap/), plus
client calls to search people and departments and read the org chart. The components are unstyled: you bring
the look. The package ships ESM with TypeScript types.

- `@pigeonholes/quelldap`: provider, sign-in, navbar, guards, sign-out, and the `LoginForm`.
- `@pigeonholes/quelldap/client`: `searchPeople`, `listDepartments`, `fetchOrgChart` and `useOrgChart`.

Your app has two halves. The React side (this package) runs in the browser. A small server (your own, or the
example routes in `examples/loggedin-user/`) holds the <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> client secret and makes the directory calls with
its own token. The browser never sees the secret or the token.

## Contents

1. [Install](#install)
2. [Set up the client app in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>](#set-up-the-client-app-in-quelldap)
3. [Routes your server needs](#routes-your-server-needs)
4. [Sign-in and reading the user](#sign-in-and-reading-the-user)
5. [The navbar](#the-navbar)
6. [Guards: groups and permissions](#guards-groups-and-permissions)
7. [Embedded login form](#embedded-login-form)
8. [Sign-out](#sign-out)
9. [Search people and departments](#search-people-and-departments)
10. [The org chart](#the-org-chart)
11. [Error handling](#error-handling)
12. [Languages](#languages)
13. [A full minimal app](#a-full-minimal-app)
14. [Develop](#develop)

## Install

```sh
npm install @pigeonholes/quelldap
```

Peer dependencies: React 18.3 or 19. Node 20 or newer to build. Copying `src/` into your codebase also works.

## Set up the client app in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>

In the <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> Admin UI, open **Client Apps** and register the app:

| Setting | Value for a local sample on port 5010 |
| --- | --- |
| Type | OIDC client |
| Scopes | `openid profile email groups` |
| Return URL | `http://localhost:5010/auth/callback` (every example uses `/auth/callback`) |
| Embedding origins | `http://localhost:5010` |
| Launch URL | `http://localhost:5010/` |
| Show in navbar | on |
| Directory scope | "Search and read users, groups and departments" (for search and departments) |
| Org chart scope | "Read the org chart" (for the org chart) |

Copy the client ID (`qdl_...`) and the client secret into your server's environment:

| Variable | What it is |
| --- | --- |
| `QUELLDAP_URL` | Where <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> runs, e.g. `https://auth.example.com` |
| `QUELLDAP_CLIENT_ID` | The client ID, `qdl_...` |
| `QUELLDAP_CLIENT_SECRET` | The client secret. Server only, never in the browser bundle |
| `QUELLDAP_LOGIN_KEY` | Only for the embedded login form (`loginStrategy="none"`). Leave it out otherwise |

**Licence:** sign-in needs the `sso` feature (Business tier and above). The navbar and its
account menu need nothing more. App tiles for your own apps and the embedded login form need
`custom-login-form-and-navbar` (Premium and above); below that the navbar shows no tiles for them. QuellGather's
tile needs only `quellgather-support` (Business and above). The org chart needs `org-chart`
(Premium and above). Search and departments work on every tier. Without it, the org chart route answers 403 and `useOrgChart` shows an error.

## Routes your server needs

The React side calls these paths on your app's server (`authBase`, default `/auth`):

| Route | Used by | What it returns |
| --- | --- | --- |
| `GET /auth/login` | `signIn()` | Redirects to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s hosted sign-in |
| `GET /auth/callback` | <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>, after sign-in | Finishes sign-in and sends the person back |
| `GET /auth/me` | provider, on load | `{ user, permissions }` for the signed-in person, or `{ user: null }` |
| `GET /auth/apps` | navbar | The app tiles the person can open |
| `GET /auth/apps/account` | navbar | Profile and password links, photo flag |
| `POST /auth/logout` | `signOut()` | Ends the app session |
| `GET /auth/directory/search?kind=users&q=&department=` | `searchPeople` | `{ kind, items }` |
| `GET /auth/directory/departments?q=` | `listDepartments` | `{ items }` |
| `GET /auth/org-chart?depth=&start=` | `fetchOrgChart`, `useOrgChart` | The org chart (see below) |

Your server implements each route by calling <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> with its client-credentials token. The copy in
`quelldap.fastapi` in the Python package (and the Node version in `examples/loggedin-user/nodejs/`)
does this for you. The Python package `quelldap` provides the helpers it uses.

## Sign-in and reading the user

Wrap the app once in the provider. Then read the user anywhere below it.

```jsx
import { QuellDAPProvider, LoggedInUser, useLoggedInUser } from "@pigeonholes/quelldap";

export function App() {
  return (
    <QuellDAPProvider authBase="/auth" quelldapUrl="https://auth.example.com" clientId="qdl_...">
      <LoggedInUser loginStrategy="sso" loading={<p>Checking…</p>}>
        {(user) => <Dashboard user={user} />}
      </LoggedInUser>
    </QuellDAPProvider>
  );
}

function Dashboard() {
  const { user, groups, permissions, attributes, signIn, signOut, refresh } = useLoggedInUser();
  return <p>Hello, {user?.name}</p>;
}
```

**`QuellDAPProvider`** props: `authBase` (default `"/auth"`, your server's routes), `quelldapUrl` and `clientId`
(needed for the embedded form and for sign-out of every app), `navigate` (replaces `window.location.assign`, for
a router or tests), `locale` (see [Languages](#languages)), and `windowsSignIn` (default off: once per tab, a
signed-out person is sent to `/auth/silent?windows=auto`. It does nothing until <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> has its optional Kerberos module
and your server passes `windows=auto` on to the authorize request; otherwise the person just stays signed out).

**`LoggedInUser`** props:
- `loginStrategy`: `"sso"` (default) shows a Sign in button that goes to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s hosted page. `"none"` shows the
  built-in `LoginForm`.
- `loginForm`: a node that replaces the signed-out view.
- `loading`: a node or a function, shown while the session is checked.
- `children`: a node or a function that receives the user.

**`useLoggedInUser()`** returns:
- `user`: the signed-in person, or `null`.
- `groups`: their groups.
- `permissions`: their permission words, in upper case (for example `["VIEW", "EDIT"]`).
- `attributes`: their attributes, as picked for this app.
- `loading`: `true` while the session is checked.
- `signIn(options?)`: `{ returnTo }` to come back to a page after sign-in.
- `signOut(options?)`: `{ redirectTo }`, and `everywhere: false` to sign out of this app only.
- `refresh()`: re-reads the user from your server.

The user fields are `id`, `name`, `email`, `username`, `groups` (each group has `name`, `source` of `"directory"`
or `"local"`, and `attributes`), `attributes`. The token stays on your server, in an HttpOnly session cookie.
The browser only has the user record.

## The navbar

`<Navbar>` shows the app tiles, the account menu and the sign-in button. Every section is a slot, so each one can
be replaced. Missing slots render their defaults.

```jsx
import { Navbar } from "@pigeonholes/quelldap";

<Navbar
  brand={<img src="/logo.svg" alt="My app" height={24} />}
  settingsHref="https://auth.example.com/account"
  quelldapVersion="0.1.0"
  className="site-nav"
/>
```

| Prop | What it does |
| --- | --- |
| `brand` | The brand at the start of the bar. A node or a function. |
| `apps` | The app tiles. Default: fetched from `authBase + "/apps"` once signed in. Pass a list to override. |
| `appSwitcher` | Replaces the tiles. Gets `{ apps }`. |
| `profile` | Replaces the name shown next to the avatar. Gets `{ user, groups }`. |
| `settings` | Replaces the Settings link. |
| `settingsHref` | The person's own account page on <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. Used when `settings` is not given. |
| `about` | Replaces the About text. Gets `{ version }`. |
| `quelldapVersion` | Shown by the default About text. |
| `signInLabel`, `signOutLabel` | Button labels. |
| `className` | Class on the `<nav>`. |

The account menu (round avatar) has the name, **Profile**, **Password reset** and **Sign out**. Local users' profile
and password pages open on <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> and send the person back to the page they were on. Remote users get their
source's links; an empty link is shown disabled.

**Theming.** The navbar has no look of its own. Style it with `className` and these hooks:

| Hook | Part |
| --- | --- |
| `data-quelldap-navbar` | the `<nav>` |
| `data-quelldap-brand` | brand |
| `data-quelldap-apps`, `data-quelldap-tiles`, `data-quelldap-tile` | app tiles |
| `data-quelldap-account` | account area |
| `data-quelldap-avatar`, `data-quelldap-menu`, `data-quelldap-account-menu` | avatar and menu |
| `data-quelldap-signin`, `data-quelldap-signout` | sign-in and sign-out buttons |
| `data-quelldap-about` | About text |

Tile and avatar sizes are set inline (36 px). To change them, override with `!important`, or replace the
tiles with `appSwitcher`. Tiles show the app's logo, or the <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> mark when it has none.

## Guards: groups and permissions

```jsx
import { RequireGroup, RequirePermission } from "@pigeonholes/quelldap";

<RequireGroup group={["finance", "admins"]} match="any" denied={(user) => <p>No access.</p>}>
  <Invoices />
</RequireGroup>

<RequirePermission value="VIEW" denied={<p>You cannot see payroll.</p>}>
  <Payroll />
</RequirePermission>
```

`RequireGroup` takes `group` (one name or several), `match` (`"any"` or `"all"`), `loading` and `denied`. `denied`
receives the user, or `null` when signed out. `RequirePermission` takes `value` (case does not matter), `loading`
and `denied`. These guards only hide things in the browser. Check access again on your server for anything that
matters.

## Embedded login form

With `loginStrategy="none"`, `LoggedInUser` shows a form that posts the password straight to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>, handles the
second factor, and gives the sealed token to your server's `/login-token`. It asks your server's `/login-state` for a new state before each sign-in. Use `LoginForm` for your own layout:

```jsx
import { LoginForm } from "@pigeonholes/quelldap";

<LoginForm onSuccess={() => navigate("/")} labels={{ submit: "Log in" }} className="login" />
```

Props: `onSuccess(user)`, `onError(error)`, `className`, `labels`, and a render slot:

```jsx
<LoginForm>
  {(api) => (
    <form onSubmit={api.onSubmit}>
      <input value={api.username} onChange={(e) => api.setUsername(e.target.value)} />
      {api.step === "password"
        ? <input type="password" value={api.password} onChange={(e) => api.setPassword(e.target.value)} />
        : <input value={api.code} onChange={(e) => api.setCode(e.target.value)} />}
      <button disabled={api.busy}>{api.step === "password" ? "Sign in" : "Continue"}</button>
      {api.error && <p role="alert">{api.error}</p>}
    </form>
  )}
</LoginForm>
```

Use this strategy only if your server has `QUELLDAP_LOGIN_KEY` set.

## Sign-out

```jsx
import { LogoutButton } from "@pigeonholes/quelldap";

<LogoutButton redirectTo="/">Sign out</LogoutButton>
```

Sign-out ends the shared <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> session, so every app the person signed into signs out too. Pass
`everywhere: false` (in `signOut`) to sign out of this app only.

## Search people and departments

Import from `@pigeonholes/quelldap/client`. The calls go to your app's server, not to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>.

```js
import { searchPeople, listDepartments } from "@pigeonholes/quelldap/client";

const people = await searchPeople("/auth", "ali", { department: "Finance" });
// people: [{ id, displayName, mail, title, department, ... }]

const depts = await listDepartments("/auth", "fin");
// depts: [{ name: "Finance", userCount: 3 }]
```

`searchPeople` matches name, sign-in name, email, title, department and manager. `department` narrows the
results. Results come back as <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s user summaries, the same shape `/auth/directory/users` returns.
`listDepartments` lists departments of enabled users, with how many users each has. `q` searches the names.

## The org chart

`useOrgChart` reads the org chart for the signed-in person. It fetches when they sign in, and again on `refresh()`:

```jsx
import { useOrgChart } from "@pigeonholes/quelldap/client";

function MyChart() {
  const { chart, loading, error, refresh } = useOrgChart({ depth: 1 });
  if (loading) return <p>Loading…</p>;
  if (error) return <p role="alert">{error.message}</p>;
  if (!chart) return <p>You are not in the org chart.</p>;
  return <ul>{chart.nodes.map((n) => <li key={n.id}>{n.displayName} ({n.reportCount} reports)</li>)}</ul>;
}
```

Options:
- `depth`: levels of reports below the person, 0 to 5 (default 1). 0 is the person alone.
- `start`: centre the chart on someone else, by id or email (`useOrgChart({ depth: 2, start: "ana@example.com" })`).
  Your server decides who may ask for another person's chart. The example routes let any signed-in person ask.

Outside the hook, call `fetchOrgChart(authBase, { depth, start })`. It returns `null` when the person is not in the
chart.

**The shape.** The chart is one flat list, parents before children:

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

- Each node has `id`, `managerId` (`null` at the top), `depth` (0 at the top) and `reportCount`, plus the person's
  summary (`displayName`, `mail`, `sAMAccountName`, `department`, and the rest of the user summary), `title`, `managerDn`, `hasPhoto` and `phone`.
- `excludedIgnored` is how many disabled accounts were left out. Their reports move to the top.
- `start` and `depth` echo the request. Walk the list by `managerId` to draw the tree.

## Error handling

Every failing call throws a `QuellDAPError` with `code`, `status` and `message`. The hook puts the same error in `error`.

| `code` | `status` | Meaning and what to do |
| --- | --- | --- |
| `not_signed_in` | 401 | The session ended. Call `signIn()`. |
| `not_found` | 404 | For `fetchOrgChart`, the person is not in the chart, so you get `null`. For other calls, the thing does not exist. |
| `directory_unavailable` | 502 | <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> is down, or the app lacks the scope. Check the scope in the Admin UI. |
| `network` | 0 | The app's server could not be reached. Retry later. |

`useOrgChart` does not retry. Call `refresh()` from a button to try again.

## Languages

`QuellDAPProvider` takes a `locale` prop (`"en"` by default, or `"ar"`). It is a hint only:

- The built-in text for `LoginForm`, `LoggedInUser`, `LogoutButton` and `Navbar` comes from the built-in English or
  Arabic catalog. Other languages fall back to English.
- Arabic and other right-to-left languages set `dir="rtl"` and `lang` on each component's root.
- Pass `labels` (for `LoginForm`) or `signInLabel` and `signOutLabel` (for `Navbar`) to override any text.
- `LoginForm` takes a `switcher` slot, rendered above the form. A language switcher there should link to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>'s
  `/api/language/switch` or reload the page without a `lang` parameter.
- The sign-in page and the my apps list follow the person's own language (their profile, then their cookie, then the
  browser). The `locale` prop does not change them.

## A full minimal app

This is a React page with a navbar, the signed-in person's details, a search box for people and departments, and their
org chart. It pairs with the Python server in the next block. This is the app that was run end to end in a browser.

`src/main.tsx`:

```jsx
import { useState } from "react";
import { createRoot } from "react-dom/client";
import { QuellDAPProvider, LoggedInUser, Navbar, useLoggedInUser } from "@pigeonholes/quelldap";
import { searchPeople, listDepartments, useOrgChart, type DepartmentRow, type PersonRow } from "@pigeonholes/quelldap/client";

function Page() {
  const { user } = useLoggedInUser();
  const { chart, error } = useOrgChart({ depth: 1 });
  const [q, setQ] = useState("");
  const [people, setPeople] = useState<PersonRow[]>([]);
  const [depts, setDepts] = useState<DepartmentRow[]>([]);
  const [searchError, setSearchError] = useState<string | null>(null);
  async function search() {
    try {
      setPeople(await searchPeople("/auth", q));
      setDepts(await listDepartments("/auth"));
      setSearchError(null);
    } catch (e) {
      setSearchError((e as Error).message);
    }
  }
  return (
    <>
      <Navbar brand="My app" settingsHref="https://auth.example.com/account" />
      <main>
        <h1>Hello, {user?.name}</h1>
        <section aria-label="search">
          <input aria-label="search query" value={q} onChange={(e) => setQ(e.target.value)} />
          <button onClick={search}>Search</button>
          {searchError && <p role="alert">{searchError}</p>}
          <ul data-testid="people">{people.map((p, i) => <li key={p.id ?? i}>{p.displayName} · {p.department ?? ""}</li>)}</ul>
          <ul data-testid="departments">{depts.map((d) => <li key={d.name}>{d.name} ({d.userCount})</li>)}</ul>
        </section>
        <section aria-label="org chart">
          {error && <p role="alert">{error.message}</p>}
          <ul data-testid="org">{chart?.nodes.map((n) => <li key={n.id}>{String(n.displayName ?? n.id)} · {n.reportCount} reports</li>)}</ul>
        </section>
      </main>
    </>
  );
}

createRoot(document.getElementById("root")!).render(
  <QuellDAPProvider authBase="/auth" quelldapUrl="https://auth.example.com" clientId="qdl_...">
    <LoggedInUser loginStrategy="sso" loading={<p>Checking…</p>}>
      {() => <Page />}
    </LoggedInUser>
  </QuellDAPProvider>,
);
```

Server (`server.py`), using the Python package `quelldap` with its FastAPI extra (`pip install "quelldap[fastapi]"`),
which mounts the `/auth` routes:

```python
import os
from fastapi import FastAPI
from quelldap import QuellDAPClient
from quelldap.fastapi import install_loggedin_user

app = FastAPI()
auth = install_loggedin_user(
    app,
    quelldap_url=os.environ["QUELLDAP_URL"],
    client_id=os.environ["QUELLDAP_CLIENT_ID"],
    client_secret=os.environ["QUELLDAP_CLIENT_SECRET"],
    redirect_uri="http://localhost:5010/auth/callback",
    login_key_b64u=os.environ.get("QUELLDAP_LOGIN_KEY"),
)
```

Run it with `uvicorn server:app --port 5010`, and serve the built React page on the same origin so the
`/auth` routes and the cookie work.

## Develop

```
npm install
npm run typecheck
npm test     # vitest + testing-library, jsdom
npm run build
```

`npm run build` writes `dist/`: `index.js` (the components), `client.js` (the client calls) and the declaration
files. The two entries share one chunk, so the provider context exists once.
