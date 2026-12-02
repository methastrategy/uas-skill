---
name: architect
description: "Design system architecture, deep modules, clean backend boundaries, database schemas, and ADRs before coding — use when starting a system or restructuring architecture (วางแผนสถาปัตยกรรม, ออกแบบระบบ, Deep Modules, ADR)"
---

# System Architecture & Planning Hub (`/architect`)

Design coherent software architectures, deep module boundaries, clean backends, database schemas, and formal engineering specifications before writing production code.

## Reference Map

Read only the branch relevant to the current design decision:
- **Requirement Grilling & Frontier:** `references/decision-tree-grilling.md`
- **Deep Modules & Seams:** `references/deep-modules.md`
- **Clean Backend & SQL Indexing:** `references/backend-clean-architecture.md`
- **Domain Glossary & ADRs:** `references/domain-modeling.md`
- **Multi-Dimensional Tradeoffs:** `references/tradeoff-matrix.md`
- **Formal Spec & Test Seams:** `references/spec-format.md`
- **Stateless Scaling & Caching:** `references/scalability.md`
- **Clean-Room Parity & Dual Oracle:** `references/clean-room-parity-engineering.md`
- **Typed Agent Boundaries:** `references/typed-agent-boundary.md`
- **Cyclic Agent State Machines:** `references/cyclic-agent-state-machines.md`
- **Multi-Agent SOP Orchestration:** `references/multi-agent-sop-orchestration.md`
- **Model Fallback Cascades:** `references/model-fallback-cascade.md`
- **Edge SQL & PostgreSQL RLS:** `references/edge-sql-and-rls-architecture.md`
- **Zero-Trust Tunnels & Mesh:** `references/zero-trust-tunnels-and-mesh.md`
- **Frontend Hosting & Commercial TOS:** `references/frontend-hosting-matrix.md`
- **Cloudflare Edge 2026 Blueprint:** `references/cloudflare-edge-blueprint.md`

---

## 5-Phase Architecture Protocol

### 1. Inspect Context & Grill Requirements
- Inspect the existing codebase, runtime constraints, and dependencies directly before asking questions. Never ask what can be read from local files.
- When material ambiguity or branching tradeoffs remain, walk the decision tree iteratively using structured options (`ask_question` when supported), marking one recommended choice `(Recommended)`.

### 2. Define System Topology & Interface Contracts
- Partition responsibilities across clear service/component boundaries (Frontend <-> API <-> Domain <-> Storage).
- Prefer **stateless application services** decoupled from persistent state and caches.
- Specify explicit typed schemas at every boundary (Zod / Pydantic / OpenAPI / JSON-RPC). For new TypeScript MCP servers, prefer SDK v2 (`@modelcontextprotocol/server`, stateless JSON Streamable HTTP for remote / `stdio` for local).
- **Observability Contract:** Define `2–4` on-call questions upfront; mandate structured JSON logs carrying `correlationId` + `entryPoint` (avoid `source` due to ECS `source.*` reservation) alongside metrics (*that*) and traces (*where*).
- For AI-assisted pipelines, isolate routing/classification decisions behind typed schemas (`Enum`, bounded scores, flags) before dispatching heavy worker turns.

### 3. Design Deep Modules & Testable Seams
- Favor **deep modules** (simple, narrow public interfaces hiding rich internal complexity) over fragmented shallow wrappers that merely pass data through.
- Define **seams** at every external dependency (network, filesystem, clock, database, third-party SDK) so `/test` and `/build` can verify behavior deterministically without brittle mocks.
- **Numeric Quality Ratchet (`CONSTRAINTS.md`):** For long-lived or high-volume projects, lock baseline quality thresholds (coverage, latency/check budget, lint/a11y floors) in a written contract so agents hold the line rather than lowering standards.

### 4. Backend Clean Architecture & Data Modeling
- Organize by **Vertical Slice (Feature-Driven)** rather than horizontal layer-by-type sprawl so related domain logic stays localized in context.
- Keep core domain entities independent of framework and ORM details (Dependency Inversion).
- Design normalized SQL schemas with explicit indexes (B-Tree for primary/range lookups, GiST/GIN for spatial/JSONB queries), ACID transaction boundaries, and N+1 query prevention.
- **Zero-Downtime Migrations:** Respect Hyrum's Law when replacing legacy APIs/schemas — use Expand-Contract rollout and prove the replacement before deprecating old paths.

### 5. Emit Formal Specification (`plan.md`)
- Document topology, data flow, interface schemas, seams, ADRs, domain glossary, and ordered verification steps in an actionable spec (`plan.md`).
- Recommend transitioning to `/build` (or `/test` first when modifying legacy systems) once the architecture is approved.
