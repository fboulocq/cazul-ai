#!/bin/sh
# PreCompact: what it prints is used as instructions for the compaction summary.

cat <<'EOF'
The summary must keep: if this is the orchestrating session, the path of the active plan (with no plan, the request in progress and its pending steps), the current stage, the pending criteria, who has the work (executor and its ID) and the next step; if this is a delegated task, the assignment, its criteria, what is done and what is left.
Also keep what `.cazul/state.md` does not have yet: the path of `state.md`, pending decisions, who holds which assignment (agent IDs), the path of the task file being worked on, the human's standing constraints and approvals given in the chat with their date (for example no PR yet, the release version, who designs what), uncommitted changes (files and why), and background work still running (agents, commands) with what to do with its result.
EOF
