# Domain Glossary Format (`GLOSSARY.md`)

Keep `GLOSSARY.md` strictly focused on ubiquitous domain vocabulary — zero implementation details, table names, or framework jargon.

## Template

```markdown
# Domain Glossary

## <Bounded Context Name> (if multi-context)

### <Canonical Term>
- **Definition:** Precise domain meaning in 1–2 sentences.
- **Boundaries / Distinctions:** What this term is *not* (e.g., `Order` vs `Cart` vs `Shipment`).
- **Deprecated Aliases:** Legacy or ambiguous names to avoid in code and specs.
```
