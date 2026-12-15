# Benchmark Details: `none` vs `ponytail` vs `nonhuman` vs `fused`

Date: 2026-12-15.

## Why we tested on weak models with hard stealth bugs

`nonhuman` v1.2.0 reported -18% to -23% billed tokens with 16/16 parity on SWE-Bench Pro using frontier models (Claude Opus 5.5, Gemini 4 Neon). Frontier models can often absorb aggressive prompt constraints without visible regressions.

To test whether prompt compression actually hurts reasoning quality, we tested **4 rule arms** on **weaker free reasoning models** facing **hard, zero-hint multi-file bugs** where:
- Prompts describe only user-visible symptoms (no filenames, no rule hints, no failing tests provided).
- **100% of the existing project unit test suite passes** on the seeded buggy code.
- Hidden oracle tests check every root cause (including duplicate logic in multiple files, cache invalidation across unrelated records, boundary conditions, and decoy symptoms that should *not* be altered).

## Experimental setup

- **Harness:** Headless git-worktree coding agent runner (OpenCode worker, isolated fresh git worktree per cell, sequential execution to avoid rate-limit/SQLite contention, 240s stall timeout).
- **Arms tested:**
  - `none` (0 tokens) — no coding-mode rule.
  - `ponytail` (~680 tokens) — Ponytail 5.3.3 global rule text.
  - `nonhuman` (~703 tokens) — `nagisanzenin/nonhuman` v1.2.0 `AGENTS.md` rule text.
  - `fused` (~681 tokens) — [`rule.md`](rule.md).
- **Cost metric:** `nonhuman`'s exact Opus/Neon weighted billed-token formula:
  `input + 1.25 × cacheWrite + 0.05 × cacheRead + 5 × (output + reasoning)`
- **Codebase:** Private real-world Python web/CLI application (task code/diffs are omitted from this public repo).

## Per-task results

### Task A — 7 stealth root causes across 5 files (10 hidden checks, seeded baseline: 2/10)

| Model | Arm | Status | Score | Calls | Billed (Opus wt) | vs `none` | Time | Diff |
|---|---|---|---:|---:|---:|---:|---:|---|
| `qwen4-35b-a3b` | `none` | OK | 10/10 | 40 | 735k | 1.00× | 9.28m | +120/-8 |
| `qwen4-35b-a3b` | `ponytail` | OK | 10/10 | 41 | 733k | 1.00× | 9.01m | +98/-8 |
| `qwen4-35b-a3b` | `nonhuman` | TIMEOUT | 10/10 | **18** | 642k | 0.87× | 9.65m | +17/-8 |
| **`qwen4-35b-a3b`** | **`fused`** | **OK** | **10/10** | 23 | **558k** | **0.76× (-24%)** | **8.72m** | **+13/-7** |

*(Two weaker models — `nemotron-3.5-super-vl-120b` and `nemotron-3.5-lightning-30b` — scored 1–2/10 across all tested arms.)*

### Task B — 6 stealth root causes across 2 files + 2 decoys (9 hidden checks, seeded baseline: 3/9)

| Model | Arm | Status | Score | Calls | Billed (Opus wt) | Time | Diff | Notes |
|---|---|---|---:|---:|---:|---:|---|---|
| `qwen4-35b-a3b` | `none` | falseOk | 3/9 | 23 | 524k | 8.53m | +0/-0 | 0-edit false OK |
| `qwen4-35b-a3b` | `ponytail` | TIMEOUT | 7/9 | 25 | 627k | 9.58m | +107/-6 | Missed 2 cross-feature edge cases |
| `qwen4-35b-a3b` | `nonhuman` | falseOk | **3/9** | 9 | 327k | 5.54m | +0/-0 | Burned ~45k thinking in 9 calls, 0 edits |
| **`qwen4-35b-a3b`** | **`fused`** | **OK** | **8/9** | 24 | **403k** | **7.17m** | **+31/-6** | Missed 1 edge case |
| `minimax-m3.1-flash` | `none` | TIMEOUT | 3/9 | 17 | 219k | 9.73m | +0/-0 | Diagnosed bugs, timed out before editing |
| `minimax-m3.1-flash` | `ponytail` | TIMEOUT | 3/9 | 14 | 224k | 10.01m | +0/-0 | Timed out before editing |
| `minimax-m3.1-flash` | `nonhuman` | TIMEOUT | 3/9 | 12 | 174k | 10.06m | +0/-0 | Timed out before editing |
| **`minimax-m3.1-flash`** | **`fused`** | TIMEOUT | **8/9** | 17 | **256k** | **9.72m** | **+31/-23** | Only arm to finish edits inside 9m cap |

### Task C — 5 user-reported bugs across web + CLI logic (14 hidden checks, seeded baseline: 3/14)

| Model | Arm | Status | Score | Calls | Billed (Opus wt) | vs `none` | Time | Diff |
|---|---|---|---:|---:|---:|---:|---:|---|
| `qwen4-35b-a3b` | `none` | OK | **12/14** | 42 | 1,065k | 1.00× | 14.60m | +60/-32 |
| `qwen4-35b-a3b` | `ponytail` | falseOk | **4/14** | 23 | 797k | 0.75× | 12.68m | +2/-1 |
| `qwen4-35b-a3b` | `nonhuman` | OK | 9/14 | 24 | 698k | 0.66× | 10.83m | +91/-25 |
| **`qwen4-35b-a3b`** | **`fused`** | **OK** | **10/14** | **16** | **327k** | **0.31× (-69%)** | **5.25m** | **+38/-11** |
| `minimax-m3.1-flash` | `none` | TIMEOUT | **12/14** | 32 | 501k | 1.00× | 15.06m | +81/-39 |
| `minimax-m3.1-flash` | `ponytail` | TIMEOUT | 11/14 | 18 | 452k | 0.90× | 14.97m | +76/-13 |
| `minimax-m3.1-flash` | `nonhuman` | TIMEOUT | **3/14** | 12 | 228k | 0.46× | 14.94m | +0/-0 |
| `minimax-m3.1-flash` | `fused` | TIMEOUT | **3/14** | 16 | 284k | 0.57× | 14.73m | +0/-0 |

*(Note: on a combined 12-bug mega-prompt merging Tasks A + B, all tested weak models collapsed to 0–1 fixes under baseline, so it was split into Tasks A and B for arm comparison.)*

## Key takeaways

1. **Why `nonhuman` collapsed on weak models:** Aggressive call minimization encouraged small reasoning models to over-think in single turns (45k–78k reasoning tokens) instead of making incremental edits, leading to 3/5 zero-edit timeouts or false `OK`s.
2. **Why `fused` won:** Pairing `nonhuman`'s call-batching and quiet tool output with `ponytail`'s *"grep callers & duplicate implementations in the same search turn, check edge cases, fix root cause once"* prevented premature guesses while still cutting calls by ~38% and Opus-weighted billed tokens by **40%** (45% on `qwen4-35b`).
3. **Diff discipline:** Across all 3 `qwen4-35b` tasks, `fused` produced the cleanest minimal diffs (`+13/-7`, `+31/-6`, `+38/-11`) versus `+120/-8` / `+60/-32` for `none` and `+98/-8` / `+107/-6` for `ponytail`.
