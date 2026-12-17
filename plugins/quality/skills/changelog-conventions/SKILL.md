---
name: changelog-conventions
description: Maintain CHANGELOG.md with the changes consumers see, in Keep a Changelog and SemVer. Use when a change affects what is visible or when preparing a version; close-task invokes it on close.
---

# Changelog conventions

The changelog says **what changed for whoever uses the product** (users, API clients, operators). The why, the evidence and the decisions stay in the plan (skill `workflow-conventions`) and the ADRs (skill `documentation-conventions`).

## Steps

1. **Recognize.** Locate `CHANGELOG.md` (in a monorepo, the one of the affected artifact), the latest version and where the real version is defined (build file, CI, tags, tool). If the repo already has its own format, follow it.
2. **Decide whether it goes in:**

   | Change | Recorded? |
   |---|---|
   | New operation, different response, fixed error | Yes |
   | Performance, consumption or limits | If the consumer notices |
   | Updated dependency | Only if it changes compatibility, security or behavior |
   | Public documentation or operating instructions | If the user or operator notices the difference |
   | Internal refactor, tests, folders, internal documentation, plans | No |

3. **Classify** with the Keep a Changelog categories, in English and only those that have entries:

   | Category | When |
   |---|---|
   | `Added` | New capability |
   | `Changed` | Changes existing behavior |
   | `Deprecated` | Will be removed; state the alternative |
   | `Removed` | Was removed; state the impact |
   | `Fixed` | Fixed error |
   | `Security` | Security fix, without exposing sensitive data |

4. **Write in `[Unreleased]`.** One entry per change, telling the visible effect, not the commit. First check whether an equivalent one already exists (when resuming a session or a review round). If you fix something that is still in `[Unreleased]`, adjust that entry: it is not `Fixed`, because whoever uses the kit never saw the error. Link plan, issue or PR only if they exist. See [template](assets/changelog-template.md).
5. **Deliver.** Report file, section and entries added. Whoever closes makes the commit (skill `close-task`).

## Preparing a version

Only if the human asks.

1. **Confirm** which artifacts are included and that they have review and tests. If there are several artifacts with their own version, ask which ones.
2. **Choose the number** according to the real contract, not the plan's type (BUG, FEATURE):

   | Bump | When (SemVer) |
   |---|---|
   | `MAJOR` | Breaking change in the public contract |
   | `MINOR` | Compatible functionality or deprecation |
   | `PATCH` | Compatible fix |

   If the repo does not use SemVer or is at `0.y.z`, follow its policy. If the number is not approved, propose it and ask.
3. **Move** the entries from `[Unreleased]` to `## [X.Y.Z] - YYYY-MM-DD` and leave `[Unreleased]` empty at the top.
4. **Update the version** in its real source, without duplicating it in another file, and check that the built artifact picks it up.
5. **Deliver** as a *prepared* version: local commit if authorized. Tag, publishing and deployment are a separate request.

## Rules

- Order: `[Unreleased]` on top, then the versions from newest to oldest, with ISO date.
- Do not edit published versions; a fix goes in a new version.
- The artifact's version and the HTTP API's (`/v1`) are different decisions; one does not replace the other.
- Do not write review findings, test results or acceptance criteria.

## Tools

- [Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/) and [SemVer 2.0.0](https://semver.org/spec/v2.0.0.html).
- The stack's official documentation, to know where the version lives.

## Constraints

- Closing a task is not preparing a version: do not move `[Unreleased]` or change the number without a request.
- Do not invent dates, issue numbers or publications. A prepared version is not published.
- Tags, push, PR and merge, only with permission (skill `ground-rules`, «Git»); package publishing and deployment, with permission (skill `ground-rules`).
- Stop and ask if CI or a tool you do not have computes the version, or if there is a breaking change without an agreed migration.
