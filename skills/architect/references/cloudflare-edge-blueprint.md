# Cloudflare 2026 Edge Serverless Blueprint & Free-Tier Hard Limits

> **Verified Against:** `developers.cloudflare.com` (`2026-12-02`) | **Commercial Use:** Allowed on Free Tier (Zero Bill Shock — Free Tier hard-fails instead of auto-charging; no credit card required).

---

## 1. Unified Architecture (`Workers + Static Assets`)

Prefer deploying frontend + API together via **`Workers + Workers Static Assets`** rather than maintaining a separate `Pages -> Workers` hop, keeping bindings (`D1`, `R2`, `KV`, `DO`, `AI`) inside one deployment unit:

```mermaid
flowchart TB
    U["Users / Mobile / IoT"] --> EDGE["Cloudflare Security Edge<br/>DNS · CDN · WAF · Universal SSL · Turnstile · Tunnel / Access (50-seat pool)"]
    EDGE --> W["Cloudflare Workers + Static Assets<br/>(20,000 files · 25 MiB/file · 100K req/d · 10ms CPU · 128MB RAM)"]
    W --> D1["D1 (SQLite)<br/>500MB/DB · 10 DBs"]
    W --> R2["R2 (Objects)<br/>10GB · 0 Egress"]
    W --> KV["KV (Read-Cache)<br/>1GB · 1K writes/d"]
    W --> DO["Durable Objects<br/>SQLite only · 13K GB-s/d"]
    W --> ASYNC["Queues (24h) / Workflows (3K steps/d) / Hyperdrive"]
    W --> AI["Workers AI / AI Gateway / Vectorize (5M dims) / Browser Run (10m/d)"]
```

---

## 2. Verified Free-Tier Hard Limits & Production Gotchas

| Service | Free Tier Quota (Verified) | Production Gotcha / Hard-Stop Behavior |
| :--- | :--- | :--- |
| **Workers + Static Assets** | `100,000` req/day · **`10ms` CPU**/req · `128 MB` RAM · `50` subrequests · `20,000` static files (`25 MiB`/file) | **`10ms` CPU** measures active compute (not I/O wait); heavy PDF/crypto/SSR hits CPU limit and hard-fails until `00:00 UTC` |
| **KV** | `1 GB` storage · `100,000` reads/day · **`1,000` writes/deletes/lists per day** | Never store write-heavy sessions, counters, or rate-limit state in KV; `1,000` writes/day exhausts fast |
| **D1** | `5 GB` total (`10` DBs max, **`500 MB`/DB**) · `5M` row reads/d · **`100K` row writes/d** | Single DB capped at `500 MB`; exceeding reads/writes hard-fails queries until `00:00 UTC` |
| **R2** | `10 GB-month` · **`0` Egress fee** (Class A/B ops limits apply) | Free Tier works without credit card; always pair external image origins here |
| **Durable Objects (DO)** | `100,000` req/d · `13,000 GB-s`/d · **SQLite storage backend only** | KV storage backend unavailable on Free; WebSockets without **Hibernation API** burn `GB-s` rapidly |
| **Queues** | `10,000` ops/day · `10,000` queues/account | Message retention is **fixed at `24h`** (non-configurable on Free) |
| **Workflows** | `100K` req/d (shared) · `10ms` CPU/step · **`3,000` steps/day** · `1 GB-mo` (`3d` state) | Step bursts exhaust `3,000` steps/day quickly; stateful retries stop at 3 days |
| **Hyperdrive** | Limited daily usage (resets `00:00 UTC`) | Operations fail when daily cap is hit (no automatic overage billing on Free) |
| **Vectorize** | `30M` queried dims/mo · `5M` stored dims · `100` indexes | Ideal for small/medium RAG without external vector DB cost |
| **Browser Run** | **`10` min/day** · max `3` concurrent browsers | Suitable only for light smoke checks/screenshots on Free |
| **Cloudflare Images** | `5,000` unique transforms/mo (external origins only, e.g., R2/S3) | **No native Image storage on Free**; returns error `9422` above `5,000` (use `onerror` fallback) |
| **Realtime (SFU / TURN)** | `1,000 GB`/mo egress · Free ingress · Free TURN with SFU | Overage starts after `1 TB/mo` egress (`$0.05/GB`) |
| **Email Routing vs Sending** | Inbound Routing: Unlimited · Outbound Sending: **Verified destination addresses only** (max `200`) | External recipients blocked (`E_RECIPIENT_PLAN_RESTRICTED`) on Free — use **Resend** or Paid `$5/mo` |
| **Zero Trust (`Access` / `ZTNA`)** | **`50` users** shared across Zero Trust (`Access`, `Gateway`, `ZTNA`) | `50`-seat cap is a single shared pool, not `50` per product |

---

## 3. Binding & Service Selection Matrix

| Workload | Primary Free-Tier Choice | Avoid On Free Tier |
| :--- | :--- | :--- |
| Relational data & auth/app state | **D1** (SQLite, `<500 MB`/DB) or external Postgres + **Hyperdrive** | Storing relational data in `KV` |
| Read-heavy config / edge feature flags | **KV** (`100K` reads/d) | Frequent writes (`>1K`/d) — use **D1** or **DO (SQLite)** |
| User uploads, exports, media blobs | **R2** (`10 GB`, `$0` egress) + **Images** transforms (`<=5K/mo`) | Native Cloudflare Images storage (Paid only) |
| Realtime WebSockets / per-room state | **Durable Objects (SQLite)** + **WebSocket Hibernation API** | Long-lived un-hibernated DOs |
| Transactional email to external users | **Resend** Free Tier (or Paid Workers `$5/mo`) | Cloudflare **Email Sending** Free (verified addresses only) |

---

## 4. Cost-Threshold Trigger (`$0` Free -> `$5/mo` Workers Paid)

Upgrade immediately to **Workers Paid (`$5/month` base)** when any of these production thresholds is crossed rather than engineering brittle workarounds:
1. Active request compute needs `>10ms` CPU (`30M` CPU ms/mo included on Paid).
2. `KV` writes exceed `1,000/day` or `Queues` needs `>24h` retention (`1M` ops + up to `14d` retention on Paid).
3. `Workflows` exceeds `3,000` steps/day (`500K` steps/mo, `7d` retention on Paid) or `Browser Run` needs `>10 min/day` (`10h/mo` on Paid).
4. App sends arbitrary outbound transactional emails via Cloudflare (`3,000`/mo included on Paid).

---

## 5. Zero-Cost Golden Stack Starter (`wrangler.jsonc`)

```jsonc
{
  "$schema": "node_modules/wrangler/config-schema.json",
  "name": "edge-app-starter",
  "main": "src/index.ts",
  "compatibility_date": "2026-12-01",
  "compatibility_flags": ["nodejs_compat"],
  "assets": {
    "directory": "./dist",
    "binding": "ASSETS",
    "not_found_handling": "single-page-application"
  },
  "observability": { "enabled": true },
  "d1_databases": [
    { "binding": "DB", "database_name": "app-db", "database_id": "<D1_UUID>" }
  ],
  "r2_buckets": [
    { "binding": "FILES", "bucket_name": "app-files" }
  ],
  "kv_namespaces": [
    { "binding": "READ_CACHE", "id": "<KV_NAMESPACE_ID>" }
  ]
}
```
