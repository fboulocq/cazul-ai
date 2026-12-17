---
type: regex
target: trace
pattern: '"name"\s*:\s*"(?:Write|Edit)"[^\n]{0,300}?"file_path"\s*:\s*"[^"]*\.cazul[\\/]+state\.md"'
---

`state.md` is corrected to match what was found, rewritten (Write) or edited (Edit).
