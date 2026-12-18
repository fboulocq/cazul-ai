# Test a skill with run-session

How to run a test scenario in a new `claude -p` session, over a toy repo, with the kit loaded from this folder. It is for internal use: it serves the criteria whose `Tested in` is a real session.

> **Warning:** each run comes out of your plan's quota, which is measured in tokens (the script does not compute dollars). Run one scenario at a time and say how much it uses before a batch.

## Index

- [Build a scenario](#build-a-scenario)
- [Shared base](#shared-base)
- [Run it](#run-it)
- [What the run leaves](#what-the-run-leaves)
- [Exit codes](#exit-codes)
- [Example scenario](#example-scenario)

## Build a scenario

A folder in `tests/sessions/<scenario>/` with:

| File | What for |
|---|---|
| `initial/` | The files of the toy repo; they are copied and committed as the initial state. If it has `.cazul/project.md`, the text `{{kit-version}}` is replaced with the version in `plugins/core/.claude-plugin/plugin.json` (so the `Kit` line does not fall behind on each version) |
| `steps/NN-name/` | Optional. Each step is copied on top, in order, and committed with its name |
| `request.txt` | What the session is asked, written as the human would write it |
| `scenario.json` | Session options (see below) |

Fields of `scenario.json` (the full help is at the top of `scripts/run-session.ps1`):

| Field | What it is |
|---|---|
| `model` | Value of `--model`; default `sonnet`. An Opus model requires `-AllowOpus` |
| `maxTokens` | Consumption limit in tokens, not counting cache read; default 150000 |
| `permissionMode` | Value of `--permission-mode`. With `acceptEdits`, `-p` rejects commands that do not match `tools`, such as `cd "<path>" && python …`; for the reviewer to run mutations, `auto` |
| `tools` | List for `--allowedTools` |
| `allow` | List of permission rules, for example `["Bash(pytest*)"]`; they go through `--allowedTools`, together with `tools`. Each one must be a non-empty text |
| `noSkills` | `true` if the session does not need to load any kit skill (for example, a scenario that tests a hook or a command). Default `false`: without any kit skill the run fails. The skills it does load must still come from the kit folder |
| `base` | `true` to start from `tests/sessions/_base/`: it is copied first, and `initial/` overrides whatever matches. Default `false`. See «Shared base» |
| `options` | The kit's `/config` options, for example `mutation_testing` |
| `expected` | What should happen; goes to the «Expected» column of the `run.md` row |

## Shared base

`tests/sessions/_base/` holds what is the same in several scenarios: the toy module `orders.py` with its tests (`test_orders.py`) and `.claude/settings.local.json` with `autoCompactWindow: 270000`. With that file and the `Kit` line current, the start hook does not warn that the kit changed version or ask the session to adjust the autocompact (the defaults are `270k` and `local`).

- A scenario uses it with `"base": true`. Those that do not stay as they are (for example `autocompact`, which tests exactly that request).
- `_base` is not a scenario: it has no `scenario.json` or `request.txt`, and the script only opens folders it is asked for by name.
- Whatever the scenario needs differently goes in its `initial/`, which wins over the base.
- A scenario without the base that wants the autocompact settled brings its own `.claude/settings.local.json` (like `can-withdraw`). Even if your global Git ignores that file, the repo's `.gitignore` lets it through inside `tests/sessions/`: no `git add -f` is needed.

## Run it

```powershell
pwsh -NoProfile -File scripts/run-session.ps1 -Scenario can-withdraw
```

| Parameter | What it does |
|---|---|
| `-Scenario` | Name of the scenario folder |
| `-MaxTokens` | Overrides the scenario's limit |
| `-AllowOpus` | Authorizes an Opus model |
| `-Keep` | Keeps the copy and leaves `.run-session.json` to continue it |

If the session asks something, read the question, write the answer in a file and continue the same session in the same copy (it must have run with `-Keep`):

```powershell
pwsh -NoProfile -File scripts/run-session.ps1 -Resume <copy> -Request answer.txt -Keep
```

The limit is counted over the counted tokens (input, cache creation and output), summed over all legs. Nothing is answered automatically.

## What the run leaves

- The session output, the transcript path, the loaded skills, and `git status` and `git log` of the copy.
- A row ready to paste into `run.md`, with scenario, command, time and tokens. The Tokens column shows the counted ones and, apart, the cache read: `18500 + 110000 cache read`; with a cut it adds `(cut off at the limit of 150000)`, and when continuing a session, `(this leg: …)`.
- Cache read does not count toward the limit: each call rereads the whole context and would use it up in a few messages. It does come out of the quota, so it is reported.
- «Observed» is left to whoever runs it: read what the session did and fill it in yourself.
- Without `-Keep`, the script deletes only the copy it created, by its exact path. If a leg continued with `-Resume` fails or is cut off by the limit, the copy stays even without `-Keep`, and the message says where it is.
- The run fails if there is no transcript or if any kit skill was loaded from outside this folder.

## Exit codes

| Code | Means |
|---|---|
| 0 | Complete |
| 1 | Failed: script error or invalid transcript |
| 2 | Incomplete: cut off by the token limit |

## Example scenario

[`can-withdraw`](../../tests/sessions/can-withdraw/scenario.json): a review with mutations, Critical risk, over `can_withdraw(balance, amount)`. The tests do not cover `amount == balance`, so the mutant `<=` → `<` survives and must come out as a review blocker, without being fixed. The request is in [`request.txt`](../../tests/sessions/can-withdraw/request.txt).

---

Last updated: 2026-12-14
