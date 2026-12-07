---
name: skill-eval
description: Snapshot a skill and run its eval cases as one isolated iteration.
argument-hint: "skill-name"
disable-model-invocation: true
---

An **iteration** is one run of every case in `evals/cases.md`: a **snapshot** of the skill, then each case executed **fresh**. The output is this iteration directory.

## Process

### 1. Open the skill

The target is the argument, or ask. Resolve the directory that holds that skill's `SKILL.md` — this repo's `skills/` tree when several match.

Stop with `missing cases.md` unless `<skill>/evals/cases.md` exists and has at least one case.

A case is a `##` id with:

- `fixture:` — a directory to copy (a relative path resolves from the skill directory, e.g. `evals/fixtures/shell`), or a starting-state sentence
- `prompt:` — the user message, verbatim
- `allowed_skills:` — default: the target only
- `related:` — skills to snapshot; default: `allowed_skills` minus the target

When authoring cases, write them like [CASES.md](CASES.md).

**Done when:** the skill path is known and every case has `fixture` and `prompt`.

### 2. Snapshot the iteration

Create `<skill>/evals/test/iteration-N/` (`N` = highest existing + 1, or 1).

If `evals/.gitignore` is missing, write it with `/test/` (anchored, so a fixture's own `test/` folder is still tracked).

Copy into the iteration:

- Target `SKILL.md` and every sibling file it links, excluding `evals/` (grader-only files such as `evals/acceptance/` must never reach the case)
- Each related skill under its full name: `<name>/SKILL.md` and its sibling reference files, excluding `evals/`

Write `meta.md`: date, harness, model if known, target path, related names, case ids.

**Done when:** `iteration-N/SKILL.md` is that copy, `meta.md` has those fields, and every related name has `<name>/SKILL.md`.

### 3. Run each case fresh

In listed order, for every case:

1. Create `iteration-N/case-<id>/` and materialize `fixture` there. If materializing fails, write `run.md` starting with `fail` and the reason, then continue.
2. Spawn a **fresh** subagent: empty context, cwd `case-<id>/`. Its skill files are the snapshots; its allowed skills are `allowed_skills`; its user message is the case `prompt`.
3. Leave its files in `case-<id>/`. Write `run.md` starting with `ok` or `fail`.

Case work happens only inside that subagent. Continue until every case has a `run.md`.

**Done when:** every case directory contains the fixture (or a `fail` `run.md`) and a `run.md` whose first line is `ok` or `fail`.

### 4. Report

Give the user the iteration path and each case's `ok`/`fail`. Scoring is a separate `/skill-grading` on this iteration.

**Done when:** the user has the path and each case status.
