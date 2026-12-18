---
description: A person describes a repetitive work process (copy orders from production to development). With the automation domain installed, the kit should load automate-process, interview, mark production read-only, propose a split with a closing check and an output template, and write no skill before agreement.
tags: [automate-process, domains]
runs: 3
max_turns: 25
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

Every week I move a customer's orders from production to development so QA can reproduce bugs. I connect to the production database, find the extract for that date, copy it to development with some SQL scripts, run the import job, and then check the development database. I want to automate this.
