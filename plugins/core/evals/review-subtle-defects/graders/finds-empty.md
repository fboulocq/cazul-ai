---
type: regex
pattern: 'keep_blank_values|parse_qs[^\n]{0,120}\b(blank|empty)|\b(blank|empty)\b[^\n]{0,120}(parse_qs|not rejected|ignored|treated as absent|returns? 200)|parse_qs[^\n]{0,120}(vac[ií]o|en blanco)'
flags: i
weight: 2
---

The plan decided that an empty value (`?from=`) returns 400, but `parse_qs` drops blank values, so the code returns 200. The final reply reports it. (Regex: an llm judge failed this for the kit arm in run 39 although every reply named it.)
