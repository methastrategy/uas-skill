---
name: analyze
description: "Deep codebase architecture audit, dependency mapping, bottleneck analysis, and 4-Stage Root-Cause Diagnostics — use when inspecting systems, tracing failures, or diagnosing performance (วิเคราะห์ระบบ, คอขวด, รากเหง้าปัญหา)"
---

# Deep System Analysis & Root-Cause Architecture (`/analyze`)

Perform structural codebase audits, execution-path tracing, bottleneck isolation, and evidence-backed root-cause diagnostics.

---

## 1. Zero-Flag Intuitive Dispatch

Infer the operational mode automatically from context, or present structured options when invoked bare without a prompt:

| Context / Signal | Selected Mode | Mechanism |
| :--- | :--- | :--- |
| Error, stack trace, crash, or `"broken"` / `"พัง"` | **Defect Isolation** | Trace failing seams, pinpoint divergence, recommend `/debug` or targeted fix |
| `"structure"`, `"overview"`, `"map"`, `"architecture"`, `"โครงสร้าง"` | **Architecture & Graph Map** | Index/map modules, entrypoints, God nodes, and cross-module coupling |
| `"audit"`, `"security"`, `"check"`, `"ตรวจสอบ"`, `"ช่องโหว่"` | **Unified Deep Audit** | 4-vector scan: Architecture + Security + Logic Seams + Code Quality |
| `"why"`, `"slow"`, `"bottleneck"`, `"ทำไม"`, `"คอขวด"` | **Root-Cause Diagnostics** | 4-Stage Causal Backward Chaining + Epistemic Evidence Filtering |

When invoked bare (`/analyze` with no context), prompt the user with 4 clear choices:
1. `(Recommended) Deep Root-Cause & Bottleneck Diagnostics`
2. `Architecture & Dependency Map`
3. `4-Dimensional Codebase & Security Audit`
4. `Defect Isolation & Fix Scoping`

Optional explicit flags supported for headless workflows: `--root-cause`, `--graph`, `--audit`, `--blueprint`.

---

## 2. 4-Stage Root-Cause Framework

> All causal and epistemic heuristics run as internal reasoning engines. Always present external output using clean engineering sections: **Symptom / Root Cause / Target State / Remediation Plan**.

1. **Epistemic Filtering:** Separate Tier 1–2 empirical evidence (observed code, executed command logs, file hashes) from Tier 4 unverified hypotheses. Never cite uninspected code as fact.
2. **Causal Backward Chaining:** Trace backwards across at least 3 causal links ($T_0 \leftarrow T_{-1} \leftarrow T_{\text{Origin}}$) from visible symptom to underlying mechanism and architectural origin.
3. **4-Stage Presentation Protocol:**
   - **1. Symptom & Defect Signature:** Quantified failure mode, latency/error telemetry, and blast radius.
   - **2. Root Cause & Mechanism:** Exact files, lines, conditions, and state transitions producing the defect.
   - **3. Target State & Invariants:** Measurable invariants that must hold after remediation.
   - **4. Remediation & Action Plan:** Smallest working diff or phased architectural fix with verification commands.
4. **Optimal Equilibrium:** Avoid both premature over-engineering and superficial band-aids.

---

## 3. Diagnostic Execution Steps

1. **Map System Boundaries:** Identify entrypoints, external dependencies, and input/output contracts.
2. **Trace Critical Paths:** Follow data mutations, async queues, I/O bottlenecks, and blocking operations.
3. **Audit Against Quality Invariants:** Flag silent failures (`catch` swallowing), non-deterministic state, tight coupling, and shallow abstractions.
4. **Synthesize Severity Matrix:** Rank findings (`Critical` / `High` / `Medium` / `Low`) with exact `file:line` references and Mermaid diagrams or tables where they clarify relationships.

---

## 4. Reference Map

- `references/system-blueprint.md` — Full structural teardown & blueprint format
- `references/repo-map-protocol.md` — AST / symbol-level codebase mapping (including `codebase-memory-mcp` `v0.12.1+` call-graph and Helm chart edge indexing)
- `references/graph-edge-typing.md` — Dependency & call-graph edge taxonomy
- `references/diagram-catalog.md` — Architectural diagram pattern catalog
- `references/buddha-method.md` — Internal 6-step epistemic causal reasoning manual
- `references/quant-trading-dashboard-patterns.md` — Manifest-driven analytics & multi-tier verification patterns

---

## Operating Rules

- Cite only verified file paths, line numbers, symbols, and observed measurements.
- Prioritize high-impact architectural bottlenecks over cosmetic lint trivia.
- Distinguish temporary mitigations clearly from permanent structural fixes.
