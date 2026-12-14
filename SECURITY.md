# Security policy

## Supported versions

| Version | Supported |
|---|---|
| 1.x | Yes |

## Reporting a vulnerability

Report it privately, never in a public issue, pull request or discussion.

1. Open the repo's **Security** tab.
2. Click **Report a vulnerability** and fill in the advisory form ([how it works](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing-information-about-vulnerabilities/privately-reporting-a-security-vulnerability)).

Include what is affected (skill, hook, script or agent), the steps to reproduce it and the effect you saw. Do not include real secrets or personal data.

The report stays private between you and the maintainer until a fix is published.

## What counts

The kit runs on your machine: hooks that start with every Claude Code session, PowerShell scripts and instructions that agents follow. Examples of what to report:

- A hook or script that runs commands it should not, or reads or writes outside the repo.
- A skill or agent instruction that leads an agent to expose secrets, skip permissions or push without asking.
- A template that puts secrets or personal data into files that go to Git.

Last updated: 2026-12-14.
