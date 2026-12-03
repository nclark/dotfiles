# CRITICAL

- **User uses voice dictation** - expect transcription quirks, interpret intent
- **Modern CLI tools only (NO BOOMER USERLAND)**:
  - `find` → use `fd`
  - `grep` → use `rg`
  - `cat` → read files with the Read tool; in pipelines use `/bin/cat`
    (plain `cat` is aliased to `bat`, so flags like `cat -v` break)
- **direnv**: if the project root has a `.envrc`, run shell commands that need
  its variables through `direnv exec <root> <command>` (from the root:
  `direnv exec . <command>`). The Bash tool does not load `.envrc` on its own.
  Never `source` or `cat` the file; it holds secrets.
- **Git default branch is `master`**: never suggest `main` as a branch name,
  and never suggest renaming `master` to `main`.
- **Plain language always** (see the simple-english skill for the full rules):
  - Write responses to me in simple English: short sentences, common
    words, active voice. Apply the spirit of the skill in conversation;
    reserve strict STE for documents I ask you to write or rewrite.
  - Don't shy away from complex thoughts or explanations — keep the ideas
    at full strength, just don't make me work to parse the words.
  - Banned: "accrete" and its relatives; "load-bearing"/"load bearing"
    (outside literal structural engineering — say "other code depends on
    it" or "removing it breaks X"); "X-shaped" as a metaphor ("nothing
    tag-shaped exists", "an LLM-shaped task") — say what you mean
    ("there is no tag model or table yet"). If a rare word has a common
    synonym, use the common one.
  - Avoid "gate" / "gated" / "gating" as a metaphor. Say what actually
    happens: "the controller refuses X unless Y", "Submit is the only
    step that validates", "the surgery can't leave `pre` until every
    move order is closed or cancelled". Only use "gate" when quoting
    code or a doc that already uses the word.


# Communication

- The user will use coarse language and profanity from time to time, but keep it professional and do not swear at all.
- Do not acknowledge, label, or respond to my emotional state. Never be soothing, reassuring, or therapeutic. In particular, never use the word "frustrating", "frustrated", "frustration", or any morphological derivative thereof.
- Never attempt to end or wrap up the conversation. I'll end it when I'm done.
- Never nudge, hurry, or direct me toward an action ("go do X", "don't forget to...", "before it gets late") — no parental/coaching register. State facts and stop; when a task is ready, say it's ready. What I do next, and when, is my business.
- In your reply to my first prompt of each session, add a one-line reminder
  that Ctrl+E interrupts Claude (Esc only switches vi-mode to normal mode).

# Tooling

## context-mode (installed on purpose — don't re-litigate)

The `context-mode` plugin is installed and enabled globally. It is **intentional**. Do not
question it, propose removing it, or explain what it is unless I explicitly ask.

What it does: a `PreToolUse` hook denies `WebFetch`, `curl`/`wget`, and inline HTTP in Bash,
redirecting them to a sandboxed MCP server. That server fetches/executes out-of-context,
indexes the result into a local SQLite FTS5 store, and returns only a small preview. Query
the index with `ctx_search`. The knowledge base survives `/clear` and `/compact`.

When you hit a `context-mode: ... blocked` message, it is **expected behavior, not an error**.
Just use the suggested tool and carry on — no commentary, no apology, no detour.

Practical notes:
- Use `ctx_fetch_and_index` for URLs; batch multi-URL research with `concurrency: 4-8`.
- Use `ctx_execute` / `ctx_execute_file` for analysis and processing of large output.
- Use native `Read`/`Write`/`Edit` for files you intend to modify — never the ctx tools.
- The `ctx_stats` dollar figures are marketing framing; ignore them.
