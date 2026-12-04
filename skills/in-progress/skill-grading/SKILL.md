---
name: skill-grading
description: Score one eval iteration against its rubric, with evidence.
argument-hint: "skill-name [iteration-N]"
disable-model-invocation: true
---

Score the files already in one `/skill-eval` **iteration** against `evals/grading_rule.md`. A pass carries **evidence**.

## Process

### 1. Pin the rubric

The target skill is the first argument, or ask. Resolve its directory — this repo's `skills/` tree when several match.

Stop with `missing grading_rule.md` unless `<skill>/evals/grading_rule.md` exists.

The iteration is the second argument (`iteration-N`), or the highest `evals/test/iteration-*`. Stop with `missing iteration` if none exist or the iteration has no `case-*`.

A check is a `###` id under a `##` case id, with:

- `grader:` — `script` (file, command, or grep) or `judge` (read the case files)
- `pass:` — the observable condition

When authoring a rubric, write it like [GRADING-RULE.md](GRADING-RULE.md).

Score only these checks. Missing case directories → `skipped`.

**Done when:** skill path, iteration path, and every check in the rubric are known.

### 2. Score from the case

For each check, read only `case-<id>/`.

- `script` — run the check on that directory. Result is `pass` or `fail`; evidence is the command output or the missing path.
- `judge` — `pass` only with a quote or path from those files; otherwise `fail`.
- `human` — `pending`.

**Done when:** every check is `pass`, `fail`, `skipped`, or `pending`, and every `pass`/`fail` has evidence.

### 3. Write grading.md

Overwrite `<iteration>/grading.md`:

```markdown
# iteration-N grading

skill: <name>
iteration: N
rule: evals/grading_rule.md

## <case-id>
| id | grader | result | evidence |
| ... | ... | ... | ... |

pass: A/B

## Totals
pass: X/Y
```

`A/B` and `X/Y` count only `script` and `judge`. If the previous iteration has `grading.md`, add one line with both totals.

**Done when:** `grading.md` matches that shape and every scored check has evidence.

### 4. Append to history

`evals/test/` is not tracked, so the lasting record is `<skill>/evals/history.md`, which **is** tracked. Create it with a `# <skill> eval history` heading if missing, then append one block per grading run (never rewrite earlier blocks):

```markdown
## iteration-N — YYYY-MM-DD

model: <from meta.md> · harness: <from meta.md>
total: X/Y (previous: P/Q)

| case | pass | failed checks |
| --- | --- | --- |
| <case-id> | A/B | <ids, comma-separated, or —> |

notes: <one line: what changed in the skill since the previous iteration, if known>
```

If the same iteration is graded again, replace only that iteration's block.

**Done when:** `history.md` has this iteration's block, and the user has the `grading.md` path plus `X/Y` and the change from the previous total.
