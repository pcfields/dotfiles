# Gotchas

- When committing part of a file in a repo with a lint-staged formatter hook, back up the working file first and diff it after the commit: the hook's restore of unstaged changes can misplace lines when the formatter rewrote a staged hunk.
- When splitting a change into several commits, build each one before making the next: a shared file such as `lib.rs` or a module list can make an early commit name code that only arrives in a later one.
- Untracked dotfiles in the repo root (`.bashrc`, `.gitconfig`, `.idea`, `.claude/settings.json`…) that `ls -l` shows as character devices (`c 1,3`) are the sandbox's /dev/null masks, not real files: leave them out silently; don't tell the user to delete or ignore them.
