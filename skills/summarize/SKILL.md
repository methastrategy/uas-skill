---
name: summarize
description: "High-compression factual summarization of long documents, specs, or code using Dual-Partition output separating verified facts from model inferences — use to condense complex inputs (สรุปย่อ, สกัดใจความสำคัญ)"
---

# High-Density Factual Summarization (`/summarize`)

Condense lengthy specifications, technical documents, research papers, or code modules into high-density factual summaries with zero fluff, strictly isolating observed facts from model inferences.

---

## Operational Steps

1. **Extract Critical Parameters:** Capture exact numeric constants, limits, interfaces, dependencies, and explicit architectural decisions.
2. **Eliminate Informational Fluff:** Strip conversational padding, redundant intros, and filler prose.
3. **Dual-Partition Separation:** Strictly isolate verifiable facts stated in the source from any engineering assumptions or recommendations.
4. **Synthesize Fact Matrix:** Compress structured comparisons into concise tables or high-density bullet blocks.
5. **Compression Telemetry:** Report approximate before/after word or token compression ratio.

---

## Mandatory Dual-Partition Structure

Every substantial summary must separate these two partitions explicitly:

```markdown
### Verified Facts (Source-Grounded)
- Include only statements, constants, field names, and requirements explicitly observed in the document or file.
- If a detail is absent from the source, state explicitly: "Not specified in the source."

### Inferences & Engineering Notes (Model Synthesis)
- Group all architectural opinions, gap analyses, extrapolation, and next-step suggestions here.
- Never allow model assumptions to leak into the Verified Facts section.
```

---

## Quality Checklist

- **Executive Core:** 1–2 line thesis at the top eyeline.
- **Zero Editorializing in Verified Facts:** Preserve exact constants, field names, and limits verbatim.
- **Compression Telemetry:** State source volume vs summary volume (e.g., `12,387 words -> 680 words (~94.5% compression)`).
