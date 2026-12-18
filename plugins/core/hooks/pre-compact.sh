#!/bin/sh
# PreCompact: what it prints is used as instructions for the compaction summary.

# Start mode manual (plugin option): silent in a repo without `.cazul/`, where the kit is not in use.
if [ "${CLAUDE_PLUGIN_OPTION_START_MODE:-auto}" = "manual" ]; then
  input=""
  [ ! -t 0 ] && input="$(cat)"
  project_dir="$(printf '%s' "$input" |
    grep -o -E '"cwd"[[:space:]]*:[[:space:]]*"([^"\\]|\\.)*"' |
    head -n 1 |
    sed -E 's/^"cwd"[[:space:]]*:[[:space:]]*"//; s/"$//; s/\\\\/\\/g; s/\\\//\//g')"
  [ -d "${project_dir:-.}/.cazul" ] || exit 0
fi

cat <<'EOF'
The summary must keep: if this is the orchestrating session, the path of the active plan (with no plan, the request in progress and its pending steps), the current stage, the pending criteria, who has the work (executor and its ID) and the next step; if this is a delegated task, the assignment, its criteria, what is done and what is left.
Also keep what `.cazul/state.md` does not have yet: the path of `state.md`, pending decisions, who holds which assignment (agent IDs), the path of the task file being worked on, the human's standing constraints and approvals given in the chat with their date (for example no PR yet, the release version, who designs what), uncommitted changes (files and why), and background work still running (agents, commands) with what to do with its result.
EOF
