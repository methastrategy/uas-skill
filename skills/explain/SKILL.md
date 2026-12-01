---
name: explain
description: "Deconstruct complex code, algorithms, systems, or equations from first principles with clear mental models, visual flows, minimal code examples, and common gotchas — use to teach or clarify (อธิบายโค้ด, สอน, หลักการ)"
---

# Technical Deconstruction & First-Principles Explanation (`/explain`)

Explain complex software architectures, algorithms, mathematical models, or subtle language semantics with sharp clarity, intuitive mental models, and runnable minimal examples.

## Operational Modes

| Mode | Trigger | Behavior |
| :--- | :--- | :--- |
| **Concept Breakdown (Default)** | `/explain <topic>` | Core principle, mental model, visual flow, minimal code example, and key gotchas |
| **Interactive Course (`--teach`)** | `/explain --teach` | Progressive bite-sized modules, comprehension checks, and hands-on exercises |

## Reference Map
- `references/perfect-docs-architecture.md` — Audience-first documentation layering & verified-example discipline

---

## Explanation Protocol

1. **Deconstruct Core Mechanics:** Break the subject into independent building blocks and explain the *why* behind each design constraint.
2. **Anchor with a Concrete Mental Model:** Map abstract mechanics to a sharp, accurate analogy or state-transition diagram (Mermaid when relationships branch).
3. **Provide a Minimal Working Example:** Show the cleanest runnable code snippet or step-by-step data trace demonstrating the real behavior (no pseudo-magic placeholders).
4. **Surface Critical Gotchas:** Highlight the exact edge cases, performance traps, or misconceptions that break production code.
5. **Progressive Teaching (`--teach` only):** Deliver one concise module at a time, check understanding with a targeted question or mini-exercise, and adapt pacing to the user's answers.

---

## Operating Rules

- Avoid empty academic jargon; define unavoidable technical terms precisely when first introduced.
- Every explanation must include at least one concrete artifact: a traced data flow, diagram, or runnable code snippet.
