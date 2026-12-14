# Attribution

The agent does not add trailers. Claude Code adds them by default; to avoid it, the human sets `attribution` in `~/.claude/settings.json` (see [Git and attribution](https://code.claude.com/docs/en/settings-reference#attribution)):

```json
{
  "attribution": {
    "commit": "",
    "pr": "",
    "sessionUrl": false
  }
}
```

An empty `commit` removes the `Co-Authored-By`, an empty `pr` removes the «Generated with…» line, and `sessionUrl: false` removes the `Claude-Session` from commits of cloud sessions and Remote Control. `includeCoAuthoredBy` is deprecated. A project or managed file may take precedence ([precedence](https://code.claude.com/docs/en/settings#settings-precedence)).
