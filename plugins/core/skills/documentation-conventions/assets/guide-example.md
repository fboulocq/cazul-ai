<!-- Reference example: a cazul-ai guide. It shows the expected level; the data comes from that repo. -->
# Test a skill in a real session

How to check that a skill does what it promises with a fresh agent, without the context of whoever wrote it. It serves the criteria that say «Tested in: real session».

> **Warning:** every test session comes out of your plan's quota. Say how much a batch will consume before starting it, and run one scenario at a time.

## Index

- [Before you start](#before-you-start)
- [Steps](#steps)
- [Read what it did](#read-what-it-did)
- [If something goes wrong](#if-something-goes-wrong)

## Before you start

- A small test repo, with tests that run in seconds.
- A disposable copy per scenario: the test writes memory, branches and commits.
- The request written as the human would write it, without naming the skill.

## Steps

1. Clone the test repo into a temporary folder, one per scenario:

   ```bash
   git clone -q <test-repo> <temp>/s1
   ```

2. Set up the scenario: the file, the project skill or the old `project.md` the criterion needs, with its commit.
3. Write the request to a file and pass it through stdin: `--allowedTools` accepts several values and swallows the prompt if it goes as an argument.

   ```bash
   claude -p --output-format json --permission-mode acceptEdits \
     --allowedTools Read Edit Write Glob Grep Skill "Bash(git *)" "Bash(npm *)" \
     < request.txt > output.json
   ```

4. If the agent asks a question, answer in the same session with `--resume <session_id>`, which comes in `output.json`.
5. To test «resume», open a new session without `--resume` and write `continue`.

## Read what it did

`output.json` holds only the final answer. To see the order in which it used the tools, read its transcript in `~/.claude/projects/<folder>/<session_id>.jsonl`:

| You want to know | Look for |
|---|---|
| Whether it loaded the skill | A `Skill` call with its name |
| Whether it showed something before acting | The text before the first tool that changes something |
| Whether it left the repo clean | `git status` in the copy when it ends |

Record the result in the plan's criterion, with the evidence: which request, what it did and what was checked.

## If something goes wrong

| Symptom | What to do |
|---|---|
| The agent asks for a permission it does not have | Add the tool to `--allowedTools`; if it is outside the copy, do it yourself and repeat |
| It ends at once with a file error | Use absolute paths for the request: the script changes folder |
| It consumes too much | Stop the `claude -p` processes you launched and continue with one scenario at a time |

---

Last updated: 2026-12-14
