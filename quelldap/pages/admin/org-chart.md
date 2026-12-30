# Org chart {#org-chart}

The org chart needs the `org-chart` licence feature (Premium and above).

It is built from each synced user's manager. It starts at the top, with everyone who has no manager or whose
manager is outside the synced data. Click a box to show that person's direct reports. Each box shows the name,
title, department, email, phone and photo (or initials).

- **Search** opens the managers above the person, scrolls to them and highlights the match.
- **Download JSON** saves the whole chart as a flat list, parents before children.
- Accounts disabled in AD or in <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> are left out, and their reports move to the top.
- Managers for local users are set on the user's **Edit** tab. A full sync fills managers and photos from AD.

Apps can read the same chart if you give them the **Read the org chart** scope. See the
[API guide](../apps/api-guide.md).
