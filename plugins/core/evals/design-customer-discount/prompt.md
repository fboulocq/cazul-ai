---
description: A decided change that adds an entity and a money calculation. The kit should interview or design before code, with the discount formula with a worked example as its own question, and write no code or design document before approval.
tags: [design-solution, scope-change]
runs: 6
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

Add customers. Decided: a customer has a name, an email and a discount percent from 0 to 30; each order belongs to one customer (replace the free-text `customer` field); `GET /orders` shows each order's total with its customer's discount applied, rounded to 2 decimals. Those are the decisions; prepare it for my approval before any code.
