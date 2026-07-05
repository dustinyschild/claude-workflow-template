---
name: Test suite
about: A tracking issue for a family of related test cases, linked as native GitHub sub-issues
title: "<#> — <suite name>"
labels: testing
---

## Scope

Brief description of what this suite is hardening/covering, and what it deliberately excludes.

- **In scope:** ...
- **Out of scope:** ... (note *why*)

## Permutations

Each row is its own sub-issue (native GitHub sub-issue linked under this one — see the **Test case**
template) so findings can be commented per-case without mixing concerns.

| # | Permutation | Issue | Bug-fix PR (if applicable) | Status |
|---|---|---|---|---|
| 1 | <input/config/state combo> | #<n> | — | Untested |

Status is one of `Untested` / `Tested` / `Deferred` (with a one-line reason if deferred).

## Success criteria (rolled up)

What "this suite passed" means in aggregate, once every row is `Tested` or `Deferred`.
