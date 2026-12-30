# nonhuman-ponytail-fusion

A single **~680-token** global coding rule ([`rule.md`](rule.md)) that combines the strongest parts of [`nagisanzenin/nonhuman`](https://github.com/nagisanzenin/nonhuman) and [`DietrichGebert/ponytail`](https://github.com/DietrichGebert/ponytail) — with **zero plugins, zero hooks, and zero slash-command overhead**.

Built after stress-testing both rules on **weak free reasoning models** facing **hard, zero-hint multi-file stealth bugs** (all passing 100% of existing unit tests).

## Benchmark Summary

5 paired runs across 3 hard multi-file bug-fix tasks on a real Python web/CLI codebase (`qwen4-35b-a3b` × 3 tasks + `minimax-m3.1-flash` × 2 tasks). Billed cost uses `nonhuman`'s Opus/Neon weighted formula: `input + 1.25×cacheWrite + 0.05×cacheRead + 5×(output + reasoning)`.

| Rule | Size | Task avg (5 cells) | Raw checks | `qwen4-35b` (3 tasks) | Avg calls | Billed tokens (Opus wt) | Avg time | Zero-edit collapses |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `none` (baseline) | 0 tok | 67.6% | 40/56 (71.4%) | 25/33 (75.8%) | 30.8 | 609k (`1.00×`) | 11.44m | 2/5 |
| `ponytail` 5.3.3 | ~680 tok | 63.7% | 35/56 (62.5%) | 21/33 (63.6%) | 24.2 | 567k (`0.93×`, **-7%**) | 11.25m | 1/5 |
| `nonhuman` v1.2 | ~703 tok | **50.5%** | **28/56 (50.0%)** | 22/33 (66.7%) | **15.0** | 414k (`0.68×`, **-32%**) | 10.20m | **3/5** |
| **`fused`** | **~681 tok** | **74.1%** | 39/56 (69.6%) | **28/33 (84.8%)** | 19.2 | **366k (`0.60×`, -40%)** | **9.12m** | **1/5** |

*`Task avg` is the unweighted mean across the 5 runs (tasks have 9, 10, or 14 checks, so `Raw checks` weights the 14-check task more heavily).*

Full per-task breakdown and methodology: [`BENCHMARK.md`](BENCHMARK.md).

### Why not just stack both, or use one of them?

1. **Stacking both wastes ~1,400–2,200 tokens per turn** and causes direct conflicts:
   - ~50% of the rules overlap (reuse hierarchy, minimal diffs, one test, security guards).
   - Style clash: `ponytail` optimizes for human readability (*"no clever one-liners that need decoding"*); `nonhuman` says *"Human readability is optional. Optimise for the next agent."*
2. **Pure `nonhuman` broke weak reasoning models on hard stealth bugs:**
   - Frontier models handle aggressive call-cutting fine, but smaller reasoning models crammed massive thinking turns (45k–78k reasoning tokens) into too few tool calls and collapsed into **3/5 zero-edit timeouts or zero-edit false `OK`s** (dropping accuracy from 67.6% to 50.5%).
3. **Pure `ponytail` barely reduced billed tokens (-7%):**
   - Because each model call re-reads the full conversation context, shrinking output alone without batching tool calls leaves most of the savings on the table.
4. **How `fused` fixes both (in ~681 tokens — shorter than `nonhuman` alone):**
   - **From `nonhuman`:** batch independent tool calls in one turn, locate before reading, quiet/capped tool output (`-q`, `| tail -n 30`), explicit contract preservation, and concrete security/guard checklist.
   - **From `ponytail`:** grep callers and duplicate implementations in the same search turn, check edge cases before editing, fix the root cause once in shared code, keep code readable (no obfuscated one-liners), and a compact 3-line final reply.

## Install (30 seconds)

`rule.md` is a single plain markdown file. No plugin install, no background hooks, no per-project setup.

### Windows (Claude Code + Antigravity)
```powershell
git clone https://github.com/YuriSekaii/nonhuman-ponytail-fusion.git
cd nonhuman-ponytail-fusion
powershell -ExecutionPolicy Bypass -File .\install.ps1
```
*(Copies `rule.md` to `%USERPROFILE%\.claude\CLAUDE.md` and `%USERPROFILE%\.gemini\AGENTS.md`, backing up any different existing file to `.bak`.)*

### macOS / Linux (Claude Code + Antigravity)
```bash
git clone https://github.com/YuriSekaii/nonhuman-ponytail-fusion.git
cd nonhuman-ponytail-fusion
sh ./install.sh
```
*(Or manually copy [`rule.md`](rule.md) to `~/.claude/CLAUDE.md` and/or `~/.gemini/AGENTS.md`.)*

### Other Coding Agents (Codex, Cursor, OpenCode, Windsurf, etc.)
Paste or copy [`rule.md`](rule.md) into your tool's global instructions / `AGENTS.md` / rules file.

> **Important:** If you already have `ponytail` or `nonhuman` plugins installed, disable/uninstall them first so they don't duplicate rules or waste prefix tokens alongside `rule.md`.

## Honest Caveats

- **Small sample size:** Most cells are `n = 1` on one private Python web/CLI codebase (multi-file stealth bugs where all existing unit tests pass). Single-run differences can be noisy, though `nonhuman`'s 3/5 zero-edit collapse pattern appeared across both models.
- **Tested on weak free models, not frontier:** We intentionally stress-tested on weaker reasoning models (`qwen4-35b-a3b`, `minimax-m3.1-flash`) because easy benchmarks on frontier models hide quality regressions. Frontier-model token savings come from the same call-batching mechanism already verified by `nonhuman`.
- **When NOT to use it:** If you delegate coding to **unlimited free worker subagents** where token billing is $0, plain `none` (no coding-mode rule) still slightly beat every rule on our longest 14-check task (12/14 vs 10/14). Use `fused` on your **paid/quota agents** (Claude Code, Antigravity, Codex, etc.).

## Credits & License

All Rights Reserved (Evaluation & Personal Non-Commercial Use Only; No AI Training) — see [`LICENSE`](LICENSE).

Built directly on the work and ideas of:
- [`nagisanzenin/nonhuman`](https://github.com/nagisanzenin/nonhuman) (MIT, Quan Duong)
- [`DietrichGebert/ponytail`](https://github.com/DietrichGebert/ponytail) (MIT, DietrichGebert)
