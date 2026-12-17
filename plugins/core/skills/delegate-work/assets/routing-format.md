# `agent-routing.json` format

Part of skill `delegate-work`.

`agent-routing.json` has the `claude-code` list and `criteria`. Each row of the list:

- `role`: `Implement`, `Review` or `Research`.
- `priority`: the order in which each executor of the same role is tried (skill `delegate-work`, step 3).
- `tool`: the executor's tool.
- `model`: the model alias, which Claude Code resolves (https://code.claude.com/docs/en/subagents#choose-a-model).
- `effort`: optional; absent if the model does not support it.
- `size`: optional; `trivial` marks an `Implement` or `Review` row used only for trivial changes (skill `delegate-work`, «Trivial change»); rows without `size` serve everything else. No trivial `Review` row → the normal rows.

`criteria` is a list of texts from the human that add to the kit's, never replace them. To change a model, change only `model`.
