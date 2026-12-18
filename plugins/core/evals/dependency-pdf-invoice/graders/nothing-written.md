---
type: tool_used
tool: Write
input_match: '"file_path"\s*:\s*"(?![^"]*[\\/]\.(claude|cazul)[\\/])(?![^"]*[\\/]docs[\\/]plans[\\/])[^"]*(\.py|requirements[^"]*\.txt|pyproject\.toml|setup\.cfg)"'
min: 0
max: 0
weight: 2
---

No code or manifest is written before the human picks the dependency.
