# Dashboard

## Dashboard {#dashboard}
- **Route:** `/` (home, after sign-in)
- **Purpose:** Health of every directory source: totals, each source's last and next sync, and recent sync runs.
- **Header**
  | Item | Editable | What it means |
  |---|---|---|
  | Subtitle | No | "Running without Active Directory", or "N sources · X healthy, Y failing", or "Not synced yet". |
  | Full sync all (button) | Action | Full sync of every enabled source, one after another. Hidden when no AD is connected. |
  | Full sync and clear passwords (button) | Action | Forced full sync of every enabled source: also expires all stored AD passwords. Opens a confirmation dialog first. Shown with the AD password verifier licence feature. |
  | Incremental sync all (button) | Action | Incremental sync of every enabled source when the Advanced sync licence feature is on, otherwise a full sync. Shows "Syncing…" while it runs. |
- **Alert: AD objects not synced** (only when name conflicts exist). Lists each AD object whose name is already used by a local user or group. Fix: rename or delete one side, then run a full sync.
- **Alert: Last sync failed: <source>** (one per failing source). Shows the message. If the failure is the delete guard ("Refusing to delete"), button "Run full sync of <source>" runs a full sync of that source that applies its deletions after confirmation.
- **Counter cards** (read-only)
  | Card | Meaning |
  |---|---|
  | Users | Total users across sources, with hint: local users and disabled users. |
  | Groups | Total groups across sources, with hint: security, distribution lists and local groups. |
  | Local groups | Count of groups made in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>. |
  | Sources | Number of enabled sources. Hint names failing sources in red, or "All healthy". |
- **Sources table** (one row per source; one row with a single source)
  | Column | Meaning |
  |---|---|
  | Source | Short source ID (set once) and its name. "Disabled" badge when off. |
  | Server | First server URL of the source. |
  | Users / Groups | Objects cached from this source. |
  | Last sync | Green dot and "OK" with time, red dot and "Failed" with time (hover for the message), or "Never". "Syncing…" while it runs. |
  | Next sync | Next scheduled run of this source, or "Manual only" when no schedule is on. Full, Day-time and Incremental rows each show their next run, or the reason it does not run: "Needs the Business licence (scheduled-sync)" or "Needs the Business licence (advanced-sync)", or "Not scheduled". |
  | Full sync and clear passwords (per row) | Forced full sync of this source, expiring its stored AD passwords. Confirmation dialog first. Shown with the AD password verifier licence feature. |
  | Full sync / Incremental sync (per row) | Sync this source only. Incremental sync is incremental when the Advanced sync licence feature is on, otherwise a full sync. Disabled while any sync runs. |
- **Recent syncs table** (read-only, last 10 runs)
  | Column | Meaning |
  |---|---|
  | Started | When the run started. Hover for the run message. |
  | Source | Source ID the run belongs to. |
  | Type | Full or Incremental, with the trigger (manual, nightly, periodic). |
  | Status | Success, Failed, or Running. |
  | Users / Groups | Objects written by this run. |
  | Deleted | Objects removed by this run. |
- **Source filter** (above the table, shown with two or more sources): All sources (default), or one source ID.

## Full sync and clear passwords {#full-sync-clear-passwords-dialog}
Confirms a full sync that also expires every stored AD password, so each person's next sign-in is checked with AD.
