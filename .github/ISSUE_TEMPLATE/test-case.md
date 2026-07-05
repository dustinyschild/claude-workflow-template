---
name: Test case
about: A single, granular test permutation with an expected outcome — one child of a test-suite issue
title: "<parent#>.<n> — <permutation being tested>"
labels: testing
---

Part of #<parent-issue-number>.

## Targeted permutation

One specific, concrete combination to test. Verbose is fine; a novel is not.

## Setup

- State/config: <the specific setup this permutation needs>
- Trigger: <the action, input, or event being exercised>

## Expected outcome

What should happen, and why (cite the code path or design decision if non-obvious). If the outcome is
genuinely unknown going in, say so instead of guessing — this case exists to discover it.

If this case is retesting a fix, reference the bug-fix PR here.

## Test instructions

Steps to arrange the setup and trigger the permutation.

## Findings

_(TBD until run — fill in: pass/fail, actual behavior observed, evidence if it failed. Failures get
filed as their own bug issue referencing this one, not fixed inline here.)_
