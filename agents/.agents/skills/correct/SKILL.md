---
name: correct
description: Agents keep making this mistake, prevent this mistake, audit agent instructions, tighten repo guardrails, enforce this rule. Mines recurring agent mistakes and agent-facing prose, fixes each at the highest enforceable level (architecture, types, lint/CI, tests, prose last), proves each check fails on a real mistake, and deletes replaced prose. Use when correcting the same agent mistake more than once or auditing AGENTS.md/docs bloat.
---

When agents keep repeating the same mistake, another line of prose rarely
stops it. Assume every future contributor only sees the files it opens, copies
the nearest example, and takes the shortest path that compiles. Change the
repo so a mistake fails loudly instead of relying on memory.

## 1. Find mistake classes and audit prose

Read recent commits, reverts, review comments, `GOTCHAS.md`, constraint
comments (`do not remove`, `keep in sync`) and agent-facing markdown
(`AGENTS.md`, `CLAUDE.md`, rules, skills, docs) in scope.

- Group recurring mistakes into **classes** (anything that happened twice, or
  a known footgun the user names).
- Classify each existing prose rule in scope as:
  1. **Restates code/checks** — already enforced by the compiler, linter,
     formatter or existing tests.
  2. **Mechanically enforceable** — could be caught by structure, types, a
     lint/CI check or a test.
  3. **Judgment call** — genuinely requires prose.

## 2. Pick the highest level that works

Fix each class at the highest level in this ladder that fits:

1. **Architecture.** Give each piece of state one owner and each task one
   supported path. Hide internals so the wrong import fails. Replace
   hand-synced lists with one source of truth. Delete dead or legacy patterns
   an agent would copy.
2. **Types.** Make the bad state unrepresentable so it cannot compile.
3. **Lint or CI check.** Add a rule or script whose error message names the
   exact file, type or function to use instead. If legacy violations already
   exist, fail only when a change introduces new ones.
4. **Behavior test.** Add or fix a test that fails when the behavior breaks
   and stays green when only internals change.
5. **Prose last.** Only for judgment calls no check can catch. Keep always-on
   root files (`AGENTS.md`) concise; move domain-specific rules to on-demand
   references or skills.

## 3. Propose before changing

List each mistake class and enforceable prose rule with:
- the evidence (commits, review comments or `file:line`),
- the level you picked and why a higher level won't work,
- the concrete change and any prose that will be deleted once enforced.

**Stop and wait for the user to confirm or adjust.**

## 4. Fix, prove, and prune

Implement the confirmed items, one logical class per commit:

- **Prove every new check catches a real violation** (a past mistake or a
  minimal bad edit) before making it pass. Wire it into the repo's local
  `check` command and CI where applicable.
- **Delete prose that is now mechanically enforced**—don't leave duplicate
  rules beside a check.
- **Never delete operational or security guardrails** until real enforcing
  code exists and passes verification.
- Any exception to a check belongs on the offending line with a concrete
  reason and human approval.

## 5. Report

Summarize each class: evidence, enforcement level added, quoted proof that it
catches the violation, prose deleted, and any judgment-call rules intentionally
kept as prose.
