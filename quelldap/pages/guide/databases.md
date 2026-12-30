# Databases

SQLite is the default and needs no setup (`QUELLDAP_DB_PATH`). To use another
database, create an empty database and set one URL in `.env`; <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> creates
and upgrades its tables on start:

```
QUELLDAP_DATABASE_URL=postgresql://quelldap:secret@db1/quelldap
# QUELLDAP_DATABASE_URL=mysql://quelldap:secret@db1/quelldap      (MySQL 8)
# QUELLDAP_DATABASE_URL=mariadb://quelldap:secret@db1/quelldap    (MariaDB 10.5+)
# QUELLDAP_DATABASE_URL=sqlite:///./data/quelldap.db
```

Hosted PostgreSQL works the same way. Supabase, Neon and Prisma Postgres all
speak the PostgreSQL protocol, so use the `postgresql://` URL from the provider
(SSL is required: add `?sslmode=require`). Use the direct connection or the
session pooler (port 5432). The transaction pooler (port 6543) is not verified
yet. Supabase is not yet covered by the test suite; this section will say so
once a run passes.

For MySQL/MariaDB create the database with `CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`
(names are matched case-insensitively, as in AD). 

Supported engines are SQLite, PostgreSQL, MySQL and MariaDB. SQL Server (including Azure SQL)
is not supported: it was dropped and is untested.

**Failover, mirror and disaster-recovery replica (all optional)**

```
QUELLDAP_DATABASE_FAILOVER_URL=postgresql://quelldap:secret@db2/quelldap
QUELLDAP_DATABASE_FAILOVER_MODE=standby        # standby (default) | mirror
QUELLDAP_DATABASE_READ_REPLICA_URL=postgresql://quelldap:secret@dr/quelldap
QUELLDAP_DATABASE_FAILOVER_COOLDOWN_SECONDS=30 # 0 = a failed primary is not retried until restart
```

<span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> reads and writes the **primary**. If it cannot be reached it uses the
**failover**, and only if that is down too the **read replica**, which is a
disaster-recovery node.

- **High availability is your database's job.** One server or a multi-zone
  active-active cluster (Patroni, Galera, RDS Multi-AZ): to <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> it is just
  an endpoint. Put it behind one URL and leave the failover empty if you can.
- **`standby` (default)**: the failover database is kept current by the
  database itself (a replica, an active-active peer). <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> only switches to
  it when the primary is unreachable, and tries the primary again after the
  cooldown. It never writes to both.
- **`mirror`**: the failover is an independent database (it may even be another
  engine) and <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> keeps it current. Each write goes to the primary first,
  then to the failover; bulk batches (a full sync) are sent to both in parallel.
  A write the failover misses is saved in the primary's `mirror_queue` table,
  in the same transaction, and replayed in order by a background worker when the
  failover returns. If a replay conflicts, or the two databases' row counts
  differ afterwards, the failover is rebuilt from the primary (the primary
  wins). Rows get the same ids on both. Limits: the two writes are not one
  atomic commit (a crash between them is repaired by the queue/compare step), and
  if the *primary* dies, writes reach only the failover, so <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> stays on
  the failover until restarted and you must rebuild the old primary from it.
  Do not combine `mirror` with a failover that already replicates the primary.
- **Disaster-recovery replica**: when only the replica is reachable <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> is
  **read-only**. Directory lookups, LDAP searches and sign-in checks keep
  working. Admin edits, syncs and token issuing answer `503`, sign-in lockout
  counters and last-used times are not updated, and the admin UI shows a banner.
  `GET /api/health` reports `readOnly`.
- Several worker processes each decide for themselves which database to use;
  mirror mode and the DR switch assume one <span class="qd-name"><span class="qd-quell">quell</span><span class="qd-dap">DAP</span></span> process.
- A full sync is read from AD first and then written as **one transaction**
  with bulk statements (500 rows each): all of it applies or none of it. It
  holds the AD objects in memory meanwhile.
