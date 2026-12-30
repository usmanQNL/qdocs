# How syncing works

| | What it does | When |
|---|---|---|
| **Incremental sync** | Pulls objects whose `uSNChanged` is above the last watermark, then lists every `objectGUID` to catch deletions | Admin clicks *Incremental sync*; optionally every N minutes or at set day-times |
| **Full sync** | Re-reads everything under the OU paths and marks anything missing as deleted. Refreshes every account's data, keeps accounts disabled in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span>, and keeps stored AD passwords that are still within their max age | Nightly (default 02:00); admin on demand |
| **Full sync and clear passwords** | A full sync that also expires every stored AD password of the source, so each user's next sign-in checks AD. Needs the AD password verifier feature; asks for confirmation | Admin on demand (Dashboard or Sources) |

Details worth knowing:

- Objects are keyed on `objectGUID`, so renames and OU moves don't break anything.
- An incremental sync automatically runs as a full sync when there's no watermark yet,
  when the DC changed (USNs are per-DC), or when the OU paths changed.
- **Deletion guard**: a sync refuses to delete more than 20% (configurable) of
  cached objects at once, in case an OU path or permission change makes
  everyone look deleted. The dashboard offers "Apply deletions anyway".
- Deleted objects are soft-deleted. Local groups that referenced them show
  the member as "Deleted in AD" (it no longer counts) until an admin removes it.
- Primary group membership (e.g. *Domain Users*), which AD never lists in
  `member`, is derived from `primaryGroupID`.
- Large groups use LDAP range retrieval; searches are paged.
- Binary blobs (`thumbnailPhoto`, certificates, etc.) are skipped. Every other
  attribute is kept in a JSON column, with core fields as indexed columns.
