#!/bin/sh
# PreCompact: what it prints is used as instructions for the compaction summary.

cat <<'EOF'
The summary must keep: if this is the orchestrating session, the path of the active plan, the current stage, the pending criteria, who has the work (executor and its ID) and the next step; if this is a delegated task, the assignment, its criteria, what is done and what is left.
Also keep what `.cazul/state.md` does not have yet: the path of `state.md`, pending decisions, who holds which assignment (agent IDs) and the path of the task file being worked on.
EOF
