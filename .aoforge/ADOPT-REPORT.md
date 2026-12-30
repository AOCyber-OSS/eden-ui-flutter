# Adopt report — eden-ui-flutter

**Adopted:** 2026-12-30 · **AOForge:** v3.5.0 · **Branch:** `aoforge/adopt` (from `chore/adopt-base` @ `46f3e6c`) · **Pushed:** no · **Mode:** migrate

## Migration

| Change | From | To | How |
| --- | --- | --- | --- |
| Planning tree | .planning | .aoforge | git mv, 317 files |
| Stamp key (.aoforge/config.json) | "devflow" | "aoforge" | rename |
| Ignore line | .gitignore:56 .planning/.skill-active | .aoforge/.skill-active | rewritten |
| Ignore line | .gitignore:57 .planning/.awareness-cache.json | .aoforge/.awareness-cache.json | rewritten |
| Ignore line | .gitignore:60 .planning/.progress-guard.json | .aoforge/.progress-guard.json | rewritten |

## Needs review

| # | Item | Inferred | Confidence | Evidence |
|---|---|---|---|---|
| 1 | adopt changed no planning content beyond the stamp key | the findings above come from the project's own files, not from the move | priority | compare the planning files with the base branch: every moved file is a 100% rename |
| 2 | validate health warning W005 | Objective directory "001-wave-a-cross-vertical-fundamentals" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 3 | validate health warning W005 | Objective directory "002-companion-shell-foundation" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 4 | validate health warning W005 | Objective directory "003-phase-1-widget-donations" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 5 | validate health warning W005 | Objective directory "004-eden-scheduler-enhancement" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 6 | validate health warning W005 | Objective directory "005-b-fuel-components" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 7 | validate health warning W005 | Objective directory "006-a4a-visual-process-canvas" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 8 | validate health warning W005 | Objective directory "007-b-trades-a-field-companion" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 9 | validate health warning W005 | Objective directory "008-dev-catalog-enrichment" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 10 | validate health warning W005 | Objective directory "009-vertical-theme-system" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 11 | validate health warning W005 | Objective directory "010-visual-polish-pass" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 12 | validate health warning W005 | Objective directory "011-compliance-overlay-primitives" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 13 | validate health warning W005 | Objective directory "012-cross-vertical-commerce-primitives" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 14 | validate health warning W005 | Objective directory "013-b-medical-clinical-primitives" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 15 | validate health warning W005 | Objective directory "014-b-retail-back-office" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 16 | validate health warning W005 | Objective directory "015-cross-vertical-commerce-completer" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 17 | validate health warning W005 | Objective directory "016-salon-specific-commerce" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 18 | validate health warning W005 | Objective directory "017-medical-eden-notes-sku" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 19 | validate health warning W005 | Objective directory "018-retail-specific-polish" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 20 | validate health warning W005 | Objective directory "019-trades-polish-fuel-quick-wins" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 21 | validate health warning W005 | Objective directory "020-a4b-visual-workflow-designer" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 22 | validate health warning W005 | Objective directory "021-a4c-template-block-builder" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 23 | validate health warning W005 | Objective directory "022-runtime-brand-tokens" doesn't follow NN-name format | low | Rename to match pattern (e.g., 01-setup) |
| 24 | validate health warning W040 | project-behind: stamped v2.13.2, AOForge v3.5.0; 1 pending, 0 need confirmation | low | Run `aof-tools upgrade --apply` (or /aoforge:status check --migrate) |
| 25 | validate health warning W051 | STACK.md was last reviewed 92 days ago, which exceeds the 90-day threshold | low | Review STACK.md and update provenance.reviewed once confirmed current. |
| 26 | 1 automatic upgrade migration pending (0016) | applied by the next session start, or by aof-tools upgrade --apply | low | aof-tools upgrade --check |

## What adopt did

- Moved 1 tree with `git mv` (history is kept).
- Renamed the config stamp key in 1 file, the CLAUDE.md block markers in 0 files, and rewrote 3 ignore lines.
- Backed up each planning directory and CLAUDE.md before converting: `/Users/markemerson/.claude/aoforge/backups/eden-ui-flutter-adopt-ce8c35f2/2026-12-30T18-41-55-080Z`.
- Wrote nothing else: no PROJECT.md, STATE.md, ROADMAP.md or STACK.md, no new CLAUDE.md block, and no upgrade migration was applied.

## Next steps

1. Work through **Needs review**; the findings come from the project's own files.
2. When satisfied: `git switch chore/adopt-base && git merge aoforge/adopt`. Nothing was pushed.
3. Bring the project up to date: `aof-tools upgrade --check`, then the next session start applies the automatic migrations, or run `aof-tools upgrade --apply`.
4. Other branches of this repository still on the old layout move when they merge this one, or by running /aoforge:adopt there.
