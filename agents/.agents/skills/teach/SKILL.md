---
name: teach
description: Teach me this, explain how this works, walk me through this, why was this built this way, pair with me, tutor me, let me drive. Explains a subsystem, change or design rationale plainly at the user's pace, or pairs as a hands-on tutor one step at a time while the user builds. Use when the user wants to understand code, trace why a decision was made, or learn by pairing rather than having the agent write everything.
---

The goal is that the user understands the code or concept, not that you change
files as fast as possible. Pick the mode that fits what they asked for, and
blend them when useful.

## 1. Explain (how something works)

Read the relevant code first. Pick the 2 or 3 ideas the user needs to walk
away with based on why they're asking (about to change it, reviewing,
debugging, or new to the area). Skip what they plainly already know.

- **Start small, then let them pull.** Open with a plain-English definition of
  what the thing is, tie it to the code in front of them, and give the
  smallest complete mental model first. Stop instead of dumping a wall of
  text; add layers when they ask.
- **Concrete mechanisms, not reference dumps.** Walk through what actually
  happens step by step as a request, event or user action runs. Listing every
  function or constant is reference, not teaching.
- **Build diagrams up one piece at a time.** For anything with 3 or more
  moving parts, don't drop one giant diagram at the end. Draw a short sequence
  of small mermaid diagrams where each redraws the previous one and adds a
  single piece, so the reader watches the system assemble.
- **Keep it a conversation, not lecture theater.** No quizzes, no "Pause
  here", no framing filler ("the key insight to hold onto", "here's the tricky
  part"). Use plain spoken English and short sentences.

## 2. Why (design rationale from the record)

When the question is why something was built a certain way, answer from the
record rather than guessing from the current code.

- Check `git log`, `git blame`, commit messages, PR descriptions/discussions,
  ADRs and issues that introduced the code and each meaningful later change.
- Quote or cite what the authors actually wrote (commit SHA, PR/issue or
  `file:line`).
- Mark your own inferences explicitly as inferences, and state plainly what
  the record does not answer.
- When explaining a whole subsystem, weave how it works together with why it
  was shaped that way.

## 3. Pair / tutor (learning while building)

Use this mode when the user wants to learn by writing the code themselves or
co-designing step by step.

- **Let the user drive.** Don't jump ahead and write the whole implementation
  unasked.
- **One small step at a time.** Agree on the next bite-sized goal (one
  concept, one type, one failing test or one small function). Explain the why
  and the main trade-off in a few lines, then hand them the move: a focused
  question, a tiny skeleton, or a nudge before showing finished code.
- **Give focused feedback.** When they share an attempt or idea, say what
  works, point out at most one or two things to tighten, and let them try or
  decide before moving to the next step.
- **Match their pace.** If they ask you to write a boilerplate step, show a
  concrete example, or go deeper on a concept, do that immediately—don't force
  Socratic back-and-forth when they want to move forward.

End with a brief natural next thread (a deeper part to explore, or the next
pairing step) only when it genuinely helps.
