<!-- Structure (Keep a Changelog category names such as Added, Changed, Fixed) in English; the content you write, in `Docs language` (skill `ground-rules`, «Language»). -->
# Changelog

Notable changes to this service are documented here. It follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [SemVer](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- The shipping notice is sent in a single request and keeps the detail of each box.

### Fixed
- Notifications are no longer repeated when an incompatible container is rejected.

## [2.4.0] - 2026-10-10

### Added
- Query a shipment's status by its business identifier.

<!--
Entries: the visible effect, not the commit.

Avoid:  fix(api): fix F01 and F02; 535 tests OK
Prefer: Notifications are no longer repeated when an incompatible container is rejected.

When preparing 2.5.0, the entries of [Unreleased] move to «## [2.5.0] - <date>»
and [Unreleased] is left empty at the top.
-->
