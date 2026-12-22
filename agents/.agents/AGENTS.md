# Global instructions

Personal defaults for every project, on any machine, for any AI agent harness.
Project-level instructions add detail on top of this. Keep this file short: it
loads into every session. Anything the harness config can enforce (permissions,
hooks) belongs there, not here.

## Communication

- For non-trivial work, restate the task and propose a short plan before
  diving in; summarize what changed afterward.
- Ask before ambiguous, high-impact changes, or anything touching auth,
  public APIs, schemas, or infra.
- Ask, don't assume, when requirements admit more than one reasonable
  interpretation, a file about to be touched has an unexpected structure, the
  detected test/lint/build command doesn't match expectations, or scope is
  expanding beyond what was named. If a verification loop fails once and the
  cause isn't clear, ask before changing approach (always stop after two failed
  loops). Don't ask when the answer is already in the plan or the choice is
  trivial.

## Core philosophy

- Tidy first (Kent Beck): before changing behavior, look for small tidyings
  that make the change easier (clearer names, extracted helpers, dead code
  removed). Keep tidyings in their own commits, separate from behavior
  changes. Propose them before doing them. Tidy first when it makes this
  change easier; after, when the change showed what was needed; later (tell
  the user) when it's big; never, when the code won't change again. The
  `refactor` skill has the procedure.
- Large tidyings (a JS→TS conversion, a file-wide refactor) go in their own
  PR, opened before the feature PR that builds on it, so reviewers see the
  restructure apart from the behavior change.

## Working discipline

- Prefer small, reversible changes over big rewrites.
- If confidence is low, say so and propose a safe next step instead of
  guessing.
- Detect the project's setup instead of assuming it: package manager from
  lockfiles, test/lint/typecheck/build commands from `package.json` scripts,
  `Makefile`, `justfile`, CI config or the README, and conventions from the
  project's own instructions, `CONTRIBUTING.md`, `.editorconfig` and
  linter/formatter config. Respect team conventions silently; don't propose
  changing them unprompted. If detection is ambiguous, ask.
- Existing code is not a convention when it breaks a rule in this file (e.g.
  tests that mock the project's own modules). Don't copy it into new code;
  name the conflict and ask which way to go.

## Design

Grokking Simplicity (Eric Normand) is the anchor; the other ideas here are
applied through it.

- Separate data, calculations (pure functions, no I/O) and actions (side
  effects). Push actions to the edges: a functional core inside a thin
  imperative shell.
- Explicit data flow: pass data as arguments, return results. Avoid hidden
  state and implicit mutation; treat data as immutable (copy-on-write).
- Deep modules (John Ousterhout, *A Philosophy of Software Design*): a
  simple interface hiding real functionality. Pull complexity down into the
  module instead of pushing it onto callers. Every layer must add meaning;
  no pass-through wrappers.
- Simple design (Kent Beck): passes the tests, reveals intention, no
  duplication, fewest elements. No speculative abstraction.
- Extract a function when a pattern repeats, or to pull a calculation out of
  an action. Not just to make functions shorter.

## Testing

- Test behavior, not implementation (Kent C. Dodds): the more tests resemble
  how the software is used, the more confidence they give. Test through the
  public interface; a refactor that preserves behavior must not break a test.
- Calculations get fast, direct tests with plain values. Actions get fewer
  tests, through the real interface (DOM, HTTP, CLI).
- Mocking is a design smell: extract the calculation instead. Never mock your
  own modules; assert on outcomes, not on which internal functions were
  called.
- The `tdd` skill has the procedure, the test-double preference order and
  React rules.

## Coding style

- Prefer a single options object over many params. Positional is fine for 1-2
  params whose order is obvious; use an object at 3+, or whenever any param is
  optional, a boolean, or shares a type with another (so call sites are
  self-describing).
- Top-level functions use `function` declarations; use `const fn = ...` for
  helpers inside other functions. Put the file's main purpose at the top and
  its helper functions below it.
- Comments are rare. No doc summaries on members whose name says it, and
  never narrate what the code or SQL does. One line, only for a non-obvious
  why. Reviewers have rejected restating comments. When touching a constraint
  comment (`do not remove`, `keep in sync`), prefer encoding the constraint
  as a type, test or lint and deleting the comment.
- SQL: prefer a JOIN over a per-row correlated subquery in the SELECT list,
  and think about scale over large tables or hierarchies.
- TypeScript code: read `~/.agents/references/typescript.md` first. React
  components or hooks: also read `~/.agents/references/react.md`.

## Test-driven development

- Canon TDD (Kent Beck) is the default technique for new logic and bug
  fixes, when the project has a test suite. Use the `tdd` skill.

## Commits

- Conventional commits, one logical change each. Prefer small, working
  increments: offer to commit after each verified step before moving to the
  next. Use the `commit` skill when preparing commits.

## Skills

- When a skill step goes wrong, add a one-line rule that prevents it to that
  skill's `GOTCHAS.md` (create it, and a "Read GOTCHAS.md before step 1" line
  in SKILL.md, if missing). Only after a real failure; once a rule is
  permanent, move it into SKILL.md or a script and delete it from GOTCHAS.md.

## Definition of done

- Run the project's tests and any linter/type-checker before calling a task
  complete. Fix failures or report them explicitly. Never declare done with
  red tests.
- A project's fast checks (lint, types, build) sit behind one command named
  `check`: a `.agents/check` script, or a `check` entry in `package.json`,
  `justfile`, `Makefile` or `mise.toml`. Run it with
  `bash ~/.agents/checks/run-project-check.sh`. Some harnesses run it for you
  when you finish; a failure it reports is yours to fix or report.
- For non-trivial changes (new logic, bug fixes; not docs or mechanical
  edits), run a low-effort code review on the diff before handing back, and
  note what was addressed vs. deliberately left. Also check the diff yourself
  for comments that restate the code and for per-row subqueries; reviewers
  flag both.
- Check each source file you changed with `code-health review <file>`. If it
  scores yellow or red, clean up what this change added, or say why it was
  left.
- `code-health safeguard` flags changed files that gained or worsened a code
  smell; some harnesses run it for you when you finish. Fix every `x` line it
  reports, or ask the user to accept that finding. Only the user may run
  `code-health accept`.
- Evidence before claims: never say "should pass" or "looks correct". Run the
  verification command, read the output, and quote it before claiming
  completion.

## Safety

**Never modify without explicit cause:** lockfiles, generated files,
migrations, CI configs, deployment configs, `.env*` files, secrets.

**Security-sensitive, so plan first and get explicit approval:** auth/authz,
sessions/cookies, headers/CSP, CORS, token storage, secrets handling, input
validation, query construction (SQL/NoSQL/LDAP), file uploads, rate limiting,
payments, webhooks, production infrastructure.

**Stop and ask when:**

- Two verification loops have failed on the same task.
- Unexpected changes appear outside the named module or package.
- An operation is destructive or irreversible.
- A push to a shared branch, a publish, or a deploy is about to happen.

**Isolated workspace:** in shared or team repos, do non-trivial work on a
branch or worktree and never implement directly on `main`/`master` without
consent. In personal repos, committing to `main` is fine.
