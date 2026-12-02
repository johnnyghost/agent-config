---
name: visual-recap
description: >-
  Turns a PR, branch, commit range, or the work done in the current chat into a
  self-contained HTML page a reviewer reads before the raw diff: executive
  summary, metrics with housekeeping checks, architecture and flow diagrams,
  before/after panels, file map, annotated side-by-side diffs, code review,
  decisions, and re-entry notes. Use when the user says `/visual-recap`, "recap
  this PR", "visual recap", "diff review", "show me what this branch changed",
  or wants a visual summary of a large or multi-file change.
license: MIT
compatibility: Any agent with shell and file access. Needs git; gh only for PR numbers. Fonts and Mermaid load from CDNs when the page opens.
metadata:
  author: joaohenriques
  version: "0.4.0"
---

# visual-recap

Builds a recap **from** a diff: the change that was just made, shown at a higher altitude than line-by-line review. The deliverable is one self-contained HTML file opened in a browser, so it works the same in Cursor, Claude Code, Codex, or any other agent.

## When to use

- User asks to recap, visualize, or review a PR, branch, commit, or range visually.
- `/visual-recap` after work in the current chat: recap the whole **work unit** of the thread (initial implementation plus later fixes, tests, docs), excluding unrelated edits that were already in the working tree before the thread started.
- A large or multi-file change, or one touching schema, API contracts, or architecture.

## When NOT to use

- Tiny or single-file diffs: say the plain diff reviews faster and offer it instead.
- The user wants a text review report with a verdict: use `review-pr` (someone else's branch) or `pre-ship-review` (their own).

## Instructions

### 1. Resolve scope

Run `scripts/collect-diff.sh` from this skill folder inside the repo:

| User gave | Run |
|---|---|
| nothing | `collect-diff.sh` (merge-base with `origin/main`, `main`, `origin/master`, `master`) |
| branch name | `collect-diff.sh <branch>` |
| range `a..b` | `collect-diff.sh a..b` |
| commit | `collect-diff.sh <sha>` |
| "uncommitted" / chat work not yet committed | `collect-diff.sh --uncommitted` (includes untracked files) |
| PR number | `collect-diff.sh --pr <n>` |

Then read the full patch with the `DIFF_CMD` lines it prints, and read changed files in full where a hunk alone hides the behaviour. If the diff is empty, ask which scope to use. If it is over ~3000 lines, ask which areas to focus on.

### 2. Build the fact sheet

Before writing any HTML, write a **fact sheet** in your working notes. It is the single source of truth for the page:

- Counts (files, +/−, commits) copied from the script output.
- Every file, function, type, endpoint, field, and config key you will name, each with its `file:line`.
- Before/after behaviour for each important change, cited to the hunk that shows it.
- The **why** and the **decisions**: from the conversation (if the work happened in this chat), the PR description, commit messages, or code comments. Label anything else "(inferred)".
- Housekeeping: whether CHANGELOG, README/docs, version, and tests changed.
- A **surface inventory**: changed routes, screens, commands, states (empty, error, loading, permission), schema entities, endpoints, and shared abstractions. Each item ends up in a section or is deliberately dropped as trivial.

Everything on the page is **grounded**: paths, names, numbers, and code come from the diff verbatim, and free writing is limited to the summary, captions, review findings, and decisions. When the diff does not show a fact, leave it out.

### 3. Write the page

Read `references/sections.md` and copy `assets/template.html`. Keep the required sections, keep each conditional section only when its trigger is in the diff, and fill them in catalog order.

- Path: the user's path if given, otherwise `~/.agents/recaps/<repo>/<YYYY-MM-DD>-<slug>.html`. Keep it out of the repo unless asked.
- Theme: light and dark (shadcn style). The page follows the OS setting and remembers the reader's toggle; leave it as is.
- Fill every `{{PLACEHOLDER}}`, delete the HTML comments and unused sections, and leave `<style>` and the scripts as they are.
- Paste diffs exactly as git printed them, one file per `script.diff` block, escaping a literal `</script` as `<\/script`.
- **Redact** secrets, tokens, `.env` values, and internal URLs everywhere on the page, e.g. `sk-•••`.
- Keep it **figure-first**: each section leads with a diagram, table, panel, or diff, with prose as the caption. About one short paragraph of prose per screen outside the summary.

### 4. Verify

- `rg -n '\{\{' <file>` returns nothing outside pasted diffs.
- Each number and name on the page matches the fact sheet.
- If a browser tool is available, view the page and take a screenshot of the summary and of one diff tab, then fix overlapping or broken sections once. Browser tools often block `file://`; serve the folder with `python3 -m http.server` and stop the server afterwards. Without a browser tool, say the page was not visually checked.

### 5. Open and report

Open the file with `open <file>` (macOS), `xdg-open <file>` (Linux), or `start <file>` (Windows). Reply with the absolute path, the summary headline, and which parts are inferred rather than read from the diff. When the scope is a PR, mention that the Code review section can copy a `gh` command that posts the selected findings as a review.

## Evolving this skill

Sections are defined in `references/sections.md` and marked up in `assets/template.html`; add or change a section in both, following "Adding a section" there. Themes are the `[data-theme]` blocks at the top of the template's `<style>`. Each sets colors, fonts, label style, radius, and shadow; a new theme is one more block with the same variables, and the toggle picks it up automatically.

## Install

Canonical path in this repo: `skills/engineering/visual-recap/`. From the repository root, run `./install.sh` to symlink it into `~/.cursor/skills/` and `~/.claude/skills/`, or `--target <dir>` for any other agent's skills directory.
