---
name: merea
description: "Reverse-engineer systems, binaries, protocols, and external posts via backward causal analysis, clean-room state replay, and competing-hypothesis testing — use when dissecting how software works (แกะกลไก, วิศวกรรมย้อนกลับ, RE)"
---

# Universal Reverse Engineering & Causal Deconstruction (`/merea`)

Start from verified observed behavior, trace backward to causal mechanisms and boundary conditions, test competing explanations with discriminating evidence, and distill portable engineering specs.

## Route Selection & Reference Map

Choose the workflow matching the artifact under inspection:
- **Conceptual systems, articles & architectures:** `references/conceptual-reverse-engineering.md` — extract inputs, mechanisms, feedback loops, incentives, and context transfer limits.
- **Cross-engine ports & state-machine remakes:** `references/deterministic-state-replay.md` — intercept system clock/PRNG, capture per-frame input/state snapshots, synthesize clean-room `SPEC.md`, and verify parity frame-by-frame.
- **Binaries & compiled software (static analysis):** Identify file format and packaging first; inspect available metadata, symbols, or decompilation via `references/rea-technical-guide.md` when authorized binary tooling (`rea`) is present. Note tool gaps honestly when unsupported.
- **Runtime instrumentation & traffic capture:** `references/dynamic-binary-instrumentation-frida.md` and `references/https-traffic-interception.md` for authorized runtime hook and protocol tracing.
- **Quantitative/trading strategy logs:** `references/ea-strategy-reverse-engineering.md` to separate observed trade signatures from unverified strategy hypotheses.
- **Structured findings report:** `references/report-template.md` for complex multi-hypothesis investigations.

---

## Causal Synthesis Protocol

1. **Freeze Observed Facts:** Record exact outputs, artifact versions, file hashes, and explicit unknowns before theorizing.
2. **Trace Backward ($T_0 \leftarrow T_{-1} \leftarrow T_{\text{Origin}}$):** Map every prerequisite input, branch condition, state mutation, and side effect needed to produce the observed outcome.
3. **Discriminate Competing Hypotheses:** List rival explanations and identify concrete evidence that separates them (branch disassembly, before/after state snapshots, registry/config deltas, or deterministic replay tests).
4. **Distill Portable Clean-Room Principles:** Separate verified mechanism specs from transfer tradeoffs and edge conditions; pass validated insights to `/optimize` or `KNOWLEDGE_REGISTRY.md` when requested.
