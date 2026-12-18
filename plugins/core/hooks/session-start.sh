#!/bin/sh
# SessionStart: states the `coordinator` entry point, the language and brevity rules and, after a compaction
# or resume, the key sections of `state.md`. Setup notices (kit version, memory size, unattended mode,
# compaction settings) are collected and printed last, under one header. What it prints reaches Claude as context.
# Option «Start mode» manual: prints only the `state.md` sections after a compaction or resume (see the end).

plugin_root="${CLAUDE_PLUGIN_ROOT:-$(dirname "$0")/..}"

# Setup notices, one per line; printed at the end under one header, only if there is any.
notices=""
add_notice() {
  if [ -n "$notices" ]; then
    notices="$notices
$1"
  else
    notices="$1"
  fi
}

input=""
if [ ! -t 0 ]; then
  input="$(cat)"
fi

# Without jq: the cwd comes in the stdin JSON; Windows backslashes arrive escaped.
project_dir="$(printf '%s' "$input" |
  grep -o -E '"cwd"[[:space:]]*:[[:space:]]*"([^"\\]|\\.)*"' |
  head -n 1 |
  sed -E 's/^"cwd"[[:space:]]*:[[:space:]]*"//; s/"$//; s/\\\\/\\/g; s/\\\//\//g')"
if [ -z "$project_dir" ]; then
  project_dir="$(pwd)"
fi

installed_version="$(sed -n 's/^[[:space:]]*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
  "$plugin_root/.claude-plugin/plugin.json" | head -n 1)"

source_name="$(printf '%s' "$input" |
  grep -o -E '"source"[[:space:]]*:[[:space:]]*"[^"]*"' |
  head -n 1 |
  sed -E 's/^"source"[[:space:]]*:[[:space:]]*"//; s/"$//')"

# After a compaction or a resume, the session lost the thread: print the key sections of `state.md` (capped)
# and ask to read it. The input has no `agent_id`, so the text is the same for the main session and for a
# subagent; the last line is for a delegated executor, which rereads its task file.
print_state() {
  case "$source_name" in
    compact | resume)
      state_file="$project_dir/.cazul/state.md"
      state_cap=700
      if [ -f "$state_file" ]; then
        echo 'cazul-ai: the context was compacted or resumed. Read `.cazul/state.md` before continuing; these are its key sections, which may be cut:'
        # Sections «In flight», «Next step», «Blockers…» and «Where I left off» (whichever exist), in that order;
        # no blank lines or one-line comments; each body is cut at its own cap (characters), so a long one does
        # not hide the others.
        tr -d '\r' < "$state_file" | awk -v cap="$state_cap" '
          BEGIN { n = split("In flight|Next step|Blockers|Where I left off", order, "|") }
          /^## / {
            key = ""
            for (i = 1; i <= n; i++) if (index($0, "## " order[i]) == 1) key = order[i]
            if (key != "") { heading[key] = $0; used[key] = 0 }
          }
          key != "" && !/^## / && $0 !~ /^[[:space:]]*$/ && $0 !~ /^[[:space:]]*<!--.*-->[[:space:]]*$/ {
            if (cut[key]) next
            used[key] += length($0) + 1
            if (used[key] > cap) { body[key] = body[key] "[section cut at the size cap; read the rest in state.md]\n"; cut[key] = 1; next }
            body[key] = body[key] $0 "\n"
          }
          END { for (i = 1; i <= n; i++) if (order[i] in heading) printf "%s\n%s", heading[order[i]], body[order[i]] }'
      fi
      echo 'cazul-ai: a delegated executor rereads its assignment (its task file) before continuing.'
      ;;
  esac
}

# Start mode (plugin option): auto states the kit at every start; manual leaves the human to load
# `coordinator` and only keeps the thread of work in progress after a compaction or resume.
if [ "${CLAUDE_PLUGIN_OPTION_START_MODE:-auto}" = "manual" ]; then
  [ -f "$project_dir/.cazul/state.md" ] && print_state
  exit 0
fi

echo 'cazul-ai is active in this project: before the first action on any request in this repo, load skill `coordinator`; a delegated task follows its assignment instead.'

project_file="$project_dir/.cazul/project.md"
if [ -n "$installed_version" ] && [ -f "$project_file" ]; then
  registered_version="$(sed -n 's/^- \*\*Kit:\*\* cazul-ai[[:space:]]*\([^[:space:]]*\).*/\1/p' \
    "$project_file" | head -n 1)"
  if [ "$registered_version" != "$installed_version" ]; then
    add_notice "cazul-ai: \`.cazul/project.md\` records kit version ${registered_version:-unrecorded} and the installed one is $installed_version. Without stopping the work, tell the human in one line and suggest skill \`sync-setup\`."
  fi
fi

# Stack plugins (optional): the `Stack:` rows of the coordinator domain map name file patterns, a plugin and its
# first skill. Offer once when the project matches, the plugin is not installed (merged into this plugin or next
# to it in the marketplace cache) and `project.md` does not name it.
domain_map="$plugin_root/skills/coordinator/assets/domains.md"
if [ -f "$domain_map" ]; then
  # One line per Stack row: plugin, first skill (`-` if none), then the file patterns, tab-separated.
  # POSIX sh only (dash on Linux): no arrays or process substitution; the find expression is built in "$@".
  stack_rows="$(awk -F'|' '/^\| Stack:/ {
      globs = ""; s = $2
      while (match(s, /`[^`]+`/)) { globs = globs " " substr(s, RSTART + 1, RLENGTH - 2); s = substr(s, RSTART + RLENGTH) }
      plugin = ""; skill = "-"
      if (match($3, /`[^`]+`/)) plugin = substr($3, RSTART + 1, RLENGTH - 2)
      if (match($4, /`[^`]+`/)) skill = substr($4, RSTART + 1, RLENGTH - 2)
      if (globs != "" && plugin != "") printf "%s\t%s\t%s\n", plugin, skill, globs }' "$domain_map")"
  tab="$(printf '\t')"
  while IFS="$tab" read -r stack_plugin stack_skill stack_globs; do
    [ -n "$stack_plugin" ] || continue
    [ -d "$plugin_root/skills/$stack_skill" ] && continue
    [ -d "$plugin_root/../../$stack_plugin" ] && continue
    [ -f "$project_file" ] && grep -q "$stack_plugin" "$project_file" && continue
    set -f
    set --
    for glob in $stack_globs; do
      [ $# -gt 0 ] && set -- "$@" -o
      set -- "$@" -name "$glob"
    done
    set +f
    if [ -n "$(find "$project_dir" -maxdepth 3 \( "$@" \) -not -path '*/node_modules/*' -print -quit 2>/dev/null)" ]; then
      add_notice "cazul-ai: this project's stack has an optional kit plugin, \`$stack_plugin\`, and it is not installed. Without stopping the work, tell the human in one line and suggest \`/plugin install $stack_plugin@cazul-ai\` (never install it); note their answer in \`## Skills\` of \`.cazul/project.md\` so it is suggested once."
    fi
  done <<EOF
$stack_rows
EOF
fi

# Language and Docs language: the session reads them even if it does not load `ground-rules` (e.g. when it
# enters through `sync-setup`). Docs language falls back to Language; alone, it counts as no language declared.
language=""
docs_language=""
if [ -f "$project_file" ]; then
  language="$(sed -n 's/^- \*\*Language:\*\*[[:space:]]*\([^[:space:]]*\).*/\1/p' "$project_file" | head -n 1)"
  docs_language="$(sed -n 's/^- \*\*Docs language:\*\*[[:space:]]*\([^[:space:]]*\).*/\1/p' "$project_file" | head -n 1)"
fi
if [ -n "$language" ] && [ -n "$docs_language" ] && [ "$docs_language" != "$language" ]; then
  echo "cazul-ai: talk to the human in $language and write what people read in the repo (plans, docs, code comments) in $docs_language; es-AR, in either, means voseo; \`.cazul/\`, text between agents, identifiers and commits, in English (skill \`ground-rules\`, «Language»)."
elif [ -n "$language" ]; then
  echo "cazul-ai: talk to the human and write what people read in $language (es-AR means voseo); \`.cazul/\`, text between agents, identifiers and commits, in English (skill \`ground-rules\`, «Language»)."
else
  echo 'cazul-ai: the project declares no language; reply in the language and register of the human message (voseo if they use it), even if the kit skills are in another language.'
fi
echo 'cazul-ai: be brief (skill `ground-rules`, «Brevity»): to the human, the result first, short and grammatical, with no introduction or recap, and a diagram or worked example if they do not follow or you repeat an explanation; between agents, fragments with every required field; code, commands, paths and errors exact.'

# Size of the memory the orchestrator reads at every start and compaction: warn when a file passes its cap.
# Bytes by `wc -c` (portable, same with CRLF); no line if the file is missing or within the cap.
state_max_bytes=6144
project_max_bytes=10240

warn_if_large() {
  file="$1" max_bytes="$2" skill_ref="$3"
  [ -f "$file" ] || return 0
  bytes="$(wc -c < "$file" | tr -d '[:space:]')"
  if [ "$bytes" -gt "$max_bytes" ]; then
    add_notice "cazul-ai: \`.cazul/$(basename "$file")\` is $(( (bytes + 512) / 1024 )) KB (cap $(( max_bytes / 1024 )) KB) and the orchestrator reads it at every start and compaction: $skill_ref"
  fi
}

warn_if_large "$project_dir/.cazul/state.md" "$state_max_bytes" 'rewrite it with its template (skill `coordinator`, «Continuity»).'
warn_if_large "$project_dir/.cazul/project.md" "$project_max_bytes" 'trim it (skill `coordinator`, «Maintaining `project.md`»).'

# Unattended mode is on only when the plugin option and the `state.md` line agree. The option is per install, so
# warn only in a repo whose `state.md` has the line and its value differs; an empty value counts as `off`.
unattended_option="${CLAUDE_PLUGIN_OPTION_UNATTENDED:-off}"
unattended_line=""
if [ -f "$project_dir/.cazul/state.md" ]; then
  unattended_line="$(tr -d '\r' < "$project_dir/.cazul/state.md" |
    sed -n 's/^- \*\*Unattended:\*\*[[:space:]]*\([^[:space:]]*\).*/<\1>/p' |
    head -n 1)"
fi
unattended_state="${unattended_line#<}"
unattended_state="${unattended_state%>}"
unattended_state="${unattended_state:-off}"
if [ -n "$unattended_line" ] && [ "$unattended_option" != "$unattended_state" ]; then
  add_notice "cazul-ai: unattended mode differs: the plugin option is \`$unattended_option\` and the \`Unattended\` line of \`.cazul/state.md\` is \`$unattended_state\`. The mode is on only when both are on and equal; only the human sets the \`state.md\` line, so do not edit it."
fi


print_state

# Autocompact: a plugin cannot set settings; if the chosen file does not match the option,
# Claude is asked to edit it. The hook never writes files. Without the variable (option never
# configured) the defaults apply.
autocompact="$(printf '%s' "${CLAUDE_PLUGIN_OPTION_AUTOCOMPACT:-270k}" | tr '[:upper:]' '[:lower:]')"
autocompact_choice="${CLAUDE_PLUGIN_OPTION_AUTOCOMPACT_FILE:-local}"
case "$autocompact_choice" in
  shared) settings_name='.claude/settings.json' ;;
  *) settings_name='.claude/settings.local.json' ;;
esac
settings_file="$project_dir/$settings_name"
min_window=100000

has_in_settings() {
  [ -f "$settings_file" ] && grep -q -E "$1" "$settings_file"
}

window_key='"autoCompactWindow"[[:space:]]*:'
disabled_key='"autoCompactEnabled"[[:space:]]*:[[:space:]]*false'
next_session='The change takes effect from the next session.'
untouched='without touching other keys or `~/.claude/`'
# The local file is not versioned: the request adds that Git must ignore it. The shared one does go to Git.
git_ignore=''
if [ "$settings_name" = '.claude/settings.local.json' ]; then
  git_ignore=' Check with `git check-ignore` that Git ignores that file; if not, add it to `.gitignore`.'
fi

if [ -n "${CLAUDE_CODE_AUTO_COMPACT_WINDOW:-}" ] || [ -n "${DISABLE_AUTO_COMPACT:-}" ]; then
  add_notice 'cazul-ai: the environment variable CLAUDE_CODE_AUTO_COMPACT_WINDOW or DISABLE_AUTO_COMPACT is set and overrides the «Compact the conversation» option.'
fi

case "$autocompact" in
  unchanged)
    if has_in_settings "$window_key" || has_in_settings '"autoCompactEnabled"[[:space:]]*:'; then
      add_notice "cazul-ai: the «Compact the conversation» option is \`unchanged\` and \`$settings_name\` has \`autoCompactWindow\` or \`autoCompactEnabled\`. With your tools, remove those two keys from that file, $untouched. $next_session$git_ignore"
    fi
    ;;
  off)
    if ! has_in_settings "$disabled_key" || has_in_settings "$window_key"; then
      add_notice "cazul-ai: the «Compact the conversation» option is \`off\` and \`$settings_name\` does not match. With your tools, leave \`autoCompactEnabled: false\` in that file and no \`autoCompactWindow\` (create the file if it does not exist), $untouched. $next_session$git_ignore"
    fi
    ;;
  *)
    window=""
    thousands=""
    case "$autocompact" in
      *k) number="${autocompact%k}" thousands=1 ;;
      *) number="$autocompact" ;;
    esac
    # No leading zeros: sh arithmetic would read the number as octal.
    while [ "${number#0}" != "$number" ]; do number="${number#0}"; done
    case "$number" in
      '' | *[!0-9]*) ;;
      # More than 7 digits is not a sane size and could overflow the arithmetic below.
      ????????*) ;;
      *)
        window="$number"
        [ -n "$thousands" ] && window=$((number * 1000))
        ;;
    esac
    if [ -z "$window" ] || [ "$window" -lt "$min_window" ]; then
      add_notice "cazul-ai: the value «${CLAUDE_PLUGIN_OPTION_AUTOCOMPACT}» of the «Compact the conversation» option is not valid (a size of at least $min_window tokens, such as \`270k\` or \`270000\`, \`unchanged\` or \`off\`); no change is requested."
    elif ! has_in_settings "$window_key[[:space:]]*$window([^0-9]|\$)" || has_in_settings "$disabled_key"; then
      add_notice "cazul-ai: the «Compact the conversation» option is $window tokens and \`$settings_name\` does not match. With your tools, set \`autoCompactWindow: $window\` (a number, in tokens) in that file and no \`autoCompactEnabled: false\` (create the file if it does not exist), $untouched. $next_session$git_ignore"
    fi
    ;;
esac

if [ -n "$notices" ]; then
  echo 'cazul-ai: setup notices. Raise them once, at the end of a reply about work in this repo, after its content and questions; never append them to an answer to an unrelated question, and do not repeat them in later replies.'
  printf '%s\n' "$notices"
fi
