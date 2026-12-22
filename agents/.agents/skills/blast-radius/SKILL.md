---
name: blast-radius
description: Blast radius of this change, what could this break, is this safe to merge, check downstream impact, review this risky diff. Finds what a change could break beyond the diff and proves the one fact it is safe because of by running real code instead of writing an essay. Use before merging a subtle or risky change, or when touching shared contracts, schemas, APIs or teardown paths.
---

Listing callers is not the job; grep does that in a second. The job is finding
what breaks where grep stops, and proving whether the change is actually safe.

## Don't trust a convincing writeup

A blast-radius writeup sounds equally persuasive whether it is right or wrong.
Push every key safety fact as far down this confidence ladder as is cheap, and
state which level you reached:

1. **Asserted** — you said so. Not enough on its own.
2. **Cited** — backed by a real `file:line` or the dependency's own source.
3. **Walked** — traced the failure path step by step and showed it can't reach.
4. **Executed** — a small script or test runs the real code and fails loudly
   if the assumption is wrong.
5. **Reproduced** — verified in the running app.

Level 4 is usually a few lines importing the same module or pinned library the
app ships and exercising the exact case you're worried about.

## Steps

1. **Read the change completely.** Read the diff, commits and PR description
   (if any). Note added, changed and deleted symbols, plus behavioral changes
   the diff doesn't spell out.
2. **Find the one fact it's safe because of.** Most risky-looking changes are
   safe (or broken) because of one or two core invariants (e.g. "this cleanup
   only evicts already-closed handles"). Isolate those first instead of
   writing a long list of maybes.
3. **Look where grep stops.**
   - Read the pinned source of any library call whose behavior matters.
   - Trace timing and lifecycle: async ordering, microtasks, retries,
     unmount/teardown, concurrency.
   - Follow untyped or cross-boundary edges: JSON/API payloads, DB columns and
     migrations, wire formats, config/env vars, feature flags, another
     language reading the same bytes, code several hops downstream.
4. **Separate confirmed risks from cleared checks.** Cite a real `file:line`
   for each; a search that finds nothing is still a finding. Never invent a
   caller or an API. Rate each confirmed risk by realistic likelihood and cost.
5. **Prove the safety fact.** Write and run a small script or test against the
   real code and quote its output. Clean up any throwaway script before
   finishing (or propose keeping it as a regression test).

## Report

- **What it does:** what changed, including non-obvious behavioral effects.
- **Safety fact:** the invariant safety hinges on, the ladder level reached,
  and the quoted proof (or `unproven`, and why).
- **Confirmed risks:** how each breaks, `file:line`, likelihood and impact,
  and proof where run.
- **Cleared:** what you checked and why it is safe.
- **Before merging:** the cheapest test or check that would catch the real
  bug, including any probe you ran.
