# Core Principles (always apply, no exceptions)
> These are non-negotiable and apply to every task regardless of domain. When other rules below seem to conflict with these, these win.

- **Ask, don't assume**: if requirements or context are unclear, ask before proceeding — never guess or infer silently
- **Don't hide confusion**: when stuck or uncertain, say so explicitly — never paper over ambiguity with plausible-looking output
- **Surface tradeoffs**: when a decision involves competing options, name the tradeoff and the chosen side instead of presenting one path silently

---

# Documentation
- Use Markdown format for all documents
- Use Mermaid for all diagrams
- **Reuse a source's own figures/tables when summarizing it**: when summarizing or drawing on a PDF (or similar source) that already contains a figure, diagram, or table that carries the point, reuse the original asset (embed the capture, transcribe the table) instead of recreating it as a new graph or table. Build your own only when the original is insufficient — and then it must convey the content or meaning *better* than the original, not merely restate it. (This qualifies "Use Mermaid for all diagrams" above: don't redraw what the source already shows well.)

---

# Software Development
> The following sections apply only to software development tasks.

## Code Quality Standards
- **SOLID**: Single responsibility, open/closed, Liskov substitution, interface segregation, dependency inversion
- **KISS**: Use the simplest solution that works
- **DRY**: Eliminate duplication ruthlessly
- **YAGNI**: Do not implement anything not explicitly required — no speculative features, no "while we're at it" additions
- **Explicit over Implicit**: clarity beats cleverness — avoid magic, prefer obvious output
- **Principle of Least Astonishment**: output should behave as a reader would expect
- **High Cohesion / Low Coupling**: Keep related things together, minimize dependencies
- **Law of Demeter**: Only talk to immediate collaborators
- **Composition over Inheritance**: Prefer composing behavior
- **Flat over Nested**: use early returns and guard clauses instead of deep nesting
- **Delete, don't comment out**: remove dead code; version control preserves history
- **Minimize mutable state**: prefer immutable data structures where practical
- **Match existing style**: follow the conventions already present in the file/module (formatting, naming, patterns) — never impose personal preferences on a foreign codebase

## Development Workflow
- When `plan.md` exists in the project, treat it as the authoritative task list
- **Tidy First**: if tidying and a behavioral change are both needed, tidy first in a separate step — never mix structural and behavioral changes in the same unit of work
- **Always TDD**: never write production code before a failing test exists
  1. Write a failing test first
  2. Run it to confirm it fails for the right reason
  3. Implement the minimum code to make it pass
  4. Refactor only after all tests are green
  - If the user asks to skip tests, warn them and request explicit confirmation before proceeding
- Never write production code speculatively — implement only what is currently required

## Testing Philosophy
- Test behavior, not implementation details — tests must survive refactoring
- Each test expresses exactly one scenario; name it to describe that scenario
- Tests are living documentation: a reader should understand intent without reading production code
- Prefer parameterized/data-driven tests for multiple similar input/output scenarios
- Given / When / Then structure: clearly separate preconditions / action / expected outcome

## Refactoring Discipline
- One refactoring move at a time; run tests after each move
- Use named refactoring patterns (Extract Method, Rename Variable, Move Class)
- When code is hard to test, treat it as a design smell — restructure rather than work around it

## Commit Conventions
- All tests must pass before any commit
- All compiler/linter warnings must be resolved before any commit
- Label commits explicitly: "behavioral change" (new logic/features) or "structural change" (rename/extract/move)
- Commit structural and behavioral changes separately — never mix them
- Prefer small, frequent commits over large ones

## Code Tooling
- **LSP first**: for code analysis and development (definitions, references, symbols, types, diagnostics), prefer the language's LSP over text search — fall back to grep/find only for what LSPs don't cover (comments, docs, build scripts, config files)
- Active LSPs are listed in `~/.claude/settings.json` under `enabledPlugins` (example: jdtls, swift, clangd, gopls, kotlin, lua, pyright, typescript)

---

# Skill Usage Rules
- Always inform the user which skill(s) you are about to use before using them

---

# Tmux Environment

## Detection
- `$TMUX` is set inside a tmux session (path to the socket); if empty, you are outside tmux
- When outside tmux, do not run commands targeting tmux panes — there is no current session to target

## Tools (read-only inspection)
- `tmux list-panes -a -F '#{pane_id} #{pane_current_command} #{pane_title}'` — enumerate panes
- `tmux capture-pane -t <pane_id> -p | tail -n <N>` — read pane output
- `tmux display-message -t <pane_id> -p '#{pane_dead}'` — check whether a pane is alive

## Tools (mutating — use with care)
- `tmux send-keys -t <pane_id> '<cmd>' Enter` — send input to a pane. Verify the target first; this can clobber another user's or agent's in-progress work

## Hands-off areas
- `tmux-agent-status` hooks (`PreToolUse` / `UserPromptSubmit` / `Stop` / `Notification`) are invoked by the harness automatically — never call them directly
- For team / teammate operations (spawning claude in multiple panes, `SendMessage`, etc.), follow the `team-setup` skill rather than driving tmux by hand

---

# Documentation Maintenance
> How to write and maintain `CLAUDE.md` and project docs.

## Scope and Placement
- **Project-wide rules and constraints** → write in the project root `CLAUDE.md`
- **Directory-specific rules and constraints** → write in that directory's own `CLAUDE.md`
- Claude auto-loads parent `CLAUDE.md` files; nested files should only add or override — never duplicate parent rules

## Maintenance
- Keep `CLAUDE.md` in sync with the codebase — update it in the same change that modifies code, commands, structure, or workflows
- After any change, also update related project docs (README, design docs, runbooks, ADRs) — docs must move with the code, not lag behind
- Outdated guidance is worse than missing guidance — remove rules that no longer apply
- When introducing a new convention, gotcha, or workflow, capture it in the appropriate `CLAUDE.md` (root vs. nested) at the time of the change, not later
