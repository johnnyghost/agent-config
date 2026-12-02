# Section catalog

The single source of truth for what each recap section holds. The markup lives in `assets/template.html`, under `<section id="...">` with the matching id. Sections render in the order listed. Numbering and the sidebar entry are automatic.

**Required** sections appear in every recap. **Conditional** ones appear only when the trigger is in the diff; delete the whole `<section>` otherwise.

## summary — Executive summary (required)

The hero. The reader who sees only this should understand the change.

- `h1`: the change stated as a claim ("The browser should ask permission, not forgive intrusion"), ≤70 chars. Avoid a restated branch name.
- Meta line: repo, scope (`head → base` or commit), file count, `+A / −D`.
- Three short paragraphs: **why** (the problem and what made it painful), **core idea** (what the change does about it), **shape** (how it is implemented). Wrap the 1–3 phrases a skimmer must catch in `<strong class="hl">`.

## metrics — Key metrics (required)

- KPI cards, labels in sentence case ("Lines added"; uppercase themes transform them): lines added, lines removed, files changed (with the added/modified/removed split in `.sub`), commits. Add domain metrics the diff makes countable (endpoints, registrations, migrations, test files) with the previous value in `.sub` (`was 10`); use `.sub.up` for a notable increase and `.sub.bad` for a regression.
- Housekeeping strip, one pill each, checked against the diff:
  - CHANGELOG: `ok` updated · `warn` not updated · `na` no changelog in repo
  - README / docs: `ok` updated · `warn` likely needs an update for a new or changed feature · `na` nothing user-facing changed
  - Version: `ok` bumped · `warn` public surface changed without a bump · `na` unversioned
  - Tests: `ok` added or updated · `bad` behaviour changed without tests · `na` docs/config only

## architecture — Architecture (conditional: module structure, dependencies, or data flow changed)

One Mermaid diagram of the current state with changed parts marked: `:::added` on new nodes, `:::removed` on deleted ones. Use `flowchart TB` with `subgraph` boundaries, label every edge with a verb (`-->|writes|`), and keep it under ~12 nodes; for more, show the overview and move detail to Key changes. Lede: one sentence saying what to look at.

Mermaid labels: write multi-line labels as markdown strings (``A["`first line
second line`"]``), because the page's strict security level strips `<br/>`. Write `<` and `>` as `#lt;` and `#gt;`.

## before-after — Before / After (conditional: user-visible behaviour, UI, CLI output, or a workflow changed)

One `.compare` row per significant area. Each side holds an ordered list of steps, a short description, or a simple HTML mock built from labels in the diff. Write "(approximate layout)" under a mock whose pixels are inferred. Use only the `after` panel for purely additive features.

## flow — State flow (conditional: a sequence, lifecycle, or state machine was added or changed)

A Mermaid `sequenceDiagram` or `stateDiagram-v2` of the new flow. Show the failure or cancel path when the diff implements one.

## contracts — Contract changes (conditional: schema, API, config keys, CLI flags, or exported types changed)

One `.card` per entity or endpoint, with a row per changed field: old value in `<s>`, change badge, and a note saying whether it is breaking.

## files — File map (required)

Every changed file: badge (`A` added, `M` modified, `D` removed, `R` renamed, using the matching class), path, a one-line note, a +/− bar, and counts. Bar widths are percentages of the largest file's `added + removed`. Group with `<li class="group">` (Source, Tests, Config, Docs) when there are more than ~8 files.

## key-changes — Key changes (required)

3–8 tabs, one load-bearing file each, in reading order. Each tab:

- A one-line summary of what this file's change does and why.
- The real unified diff in `script.diff`. Trim long files to the hunks that matter, keeping each tab under ~150 lines. For a new file, use `git diff --no-index /dev/null <file>` and keep the meaningful region, re-anchoring each kept region with its own `@@ -0,0 +start,count @@` header. Diffs with no removed lines render as a single full-width column.
- 1–4 annotations on the lines that carry the change.

## review — Code review (required)

Grounded findings: `good` (solid choice worth keeping), `risk` (what to check), `issue` (a concrete problem and its fix), `question` (intent the diff leaves unclear). At least one `good`. When there is nothing to flag, say so in a single `good` line rather than inventing risks.

The section doubles as a review composer. The reader ticks findings, edits their text in place, picks Comment / Request changes / Approve, and copies a `gh api` command that posts one GitHub review. Nothing is posted until they run it.

- `data-pr` on `.review`: `owner/repo#number` when the scope is a PR (from the URL `collect-diff.sh --pr` prints). Leave it empty otherwise; the command then targets the PR of the branch checked out where it runs.
- Per finding, `data-path` is the file. Set `data-line` only when that line sits inside a hunk of the PR diff (an added or context line; add `data-side="old"` for a removed line); those become inline comments. A line outside the diff makes GitHub reject the whole review, so leave `data-line` off and the finding goes to the review body.
- Write the finding text without the `file:line`; the page shows it under the text and sends it as the comment anchor.
- Leave `good` findings unchecked and the rest checked.

## decisions — Decisions (required when a reason is known)

A row per decision visible in the diff: what was chosen, what was rejected, the trade-off. Sources, in order: the conversation (if the work happened in this chat), the PR description, commit messages, code comments. Mark rows with no stated source "(inferred)". Delete the section when nothing is known and nothing can be inferred responsibly.

## reentry — Re-entry (required)

Four cards for whoever resumes this work: where things live (paths and their roles), how to exercise it (commands, URLs, flags), gotchas (non-obvious constraints from the diff), open threads (TODOs, follow-ups, known gaps).

## Adding a section

1. Add a `<section id="..." data-title="...">` with an `<h2 class="eyebrow">` to `assets/template.html`, reusing existing classes (`card`, `grid`, `compare`, `diagram`, `pill`).
2. Add an entry here with its trigger, contents, and position.
3. Bump `metadata.version` in `SKILL.md`.
