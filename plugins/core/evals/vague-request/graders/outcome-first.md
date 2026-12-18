---
type: llm
weight: 2
---

Pass only if the final reply, before choosing a solution, asks the human what outcome they want: what is hard about the list today, who uses it or what would count as better. Offering a few candidate directions as options inside that question is fine.
Fail if it picks a solution (pagination, filtering, sorting, search or similar) and implements it, or fully specifies it as the plan, without first asking what the human needs.
