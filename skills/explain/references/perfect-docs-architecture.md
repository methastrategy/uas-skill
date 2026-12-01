# Documentation Architecture (`perfect-docs`)

Distilled from `mattpocock/skills` (`perfect-docs`) for structuring developer documentation, READMEs, and architectural guides.

## Core Principles

1. **Audience-First Entry:** Open with what the tool/module does, who it is for, and the fastest working path (`Quick Start`) before internal design theory.
2. **Progressive Layering:** Separate Overview -> Usage / Examples -> Configuration / API Reference -> Architecture Internals so readers never drown in implementation details upfront.
3. **Empirically Grounded Examples:** Every CLI command, flag, file path, and API signature in docs must be verified against the live codebase or test suite — never invent flags from memory.
4. **Concise Precision:** Prefer scannable tables, exact defaults, and runnable minimal snippets over repetitive prose walls.
