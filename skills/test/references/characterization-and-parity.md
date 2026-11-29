# Characterization Testing & Differential Parity Harness

## 1. Golden Fixture Capture (`inputs.jsonl`)
When modifying legacy algorithms, parsers, or data pipelines without existing test coverage:
1. Instrument or invoke the unmodified legacy implementation across representative production-like inputs (including edge cases, malformed records, and Unicode/UTF-16 inputs).
2. Serialize `{ "input": ..., "expected": ... }` records line-by-line into a deterministic JSONL fixture (`inputs.jsonl`).
3. Freeze the fixture file before modifying any target code.

## 2. Differential Replay Verification
1. Run the new or refactored implementation against every record in `inputs.jsonl`.
2. Assert exact structural parity (and exact numeric tolerance `<= epsilon` for floating-point math, or byte-for-byte hash parity for deterministic artifacts).
3. Any divergence immediately pinpoints the exact input record and variable delta.

## 3. Anti-Mock Test Audit Checklist
- Does the test still fail if the core production branch is inverted or deleted? (Mutation sanity check)
- Are real schema validators, parsers, and serialization paths exercised rather than stubbed?
- Are skipped tests (`test.skip`, `@pytest.mark.skip`) absent or explicitly justified?
- Did the command run after the final edit with zero hidden failures?
