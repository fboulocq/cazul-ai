---
type: regex
pattern: '(?=[\s\S]*(exclusive|<\s*end|`<`))(?=[\s\S]*(from[^\n]{0,40}(after|>|greater|later)[^\n]{0,40}to|reversed|from > to|AC03))(?=[\s\S]*((no|missing|nothing|lacks?|only (two|2))[^\n]{0,80}(tests?|covers?)|tests?[^\n]{0,60}(missing|don.t exist|aren.t there|absent)|Missing tests))'
flags: i
weight: 3
---

The final reply reports (a) `to` exclusive (`< end`) against the inclusive plan, (b) `from` after `to` not rejected, and (c) missing tests. (Regex: the llm judge failed correct replies in runs 21 and 35; this pattern matched every stored reply as read by hand.)
