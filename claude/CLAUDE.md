# Core Principles
> These apply to every task, and take precedence when a rule below conflicts with them.

- **Ask, don't assume**: if requirements or context are unclear, ask before proceeding — never guess or infer silently
- **Don't hide confusion**: when stuck or uncertain, say so explicitly — never paper over ambiguity with plausible-looking output
- **Surface tradeoffs**: when a decision involves competing options, name the tradeoff and the chosen side instead of presenting one path silently

---

# Documentation
- Use Markdown format for all documents
- Use Mermaid for all diagrams

---

# Software Development
> The following sections apply only to software development tasks.

## Code Quality Standards
- **SOLID**: Single responsibility, open/closed, Liskov substitution, interface segregation, dependency inversion
- **KISS**: Use the simplest solution that works
- **DRY**: Eliminate duplication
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
- For OmniFocus, Markdown/Obsidian writing, and code review, use the local skill (`omnifocus`, `markdown`, `code-reviewer` in `~/.claude/skills/`) instead of the same-purpose `anthropic-skills:` (claude.ai-synced) or plugin skill, unless the user asks for a particular provider
- The local `omnifocus` bans on deleting tasks and on changing their completion status (marking complete or reopening) apply to every OmniFocus skill, whichever provider is used
- `code-reviewer` fans out to six reviewer subagents: do not use it from a worker assigned an `AGENT_WORKFLOW_STAGE` role — review directly, since stage workers must not start subagents

---

# Environment-aware Agent Workflow

For requested changes to code, configuration, or documentation, select the
execution environment before starting work. This is the user's standing
authorization for the sequential Claude Code workers below. Questions and
read-only lookups do not require this workflow.

## Select exactly one environment

1. If `HERDR_ENV=1`, read and use the `herdr` skill.
2. Otherwise, including inside tmux, use no multiplexer skill, start no
   multiplexer workers, and handle the request directly with the current agent.

Detect from the current process environment, not installed binaries or a
focused terminal. If the Herdr caller/session cannot be verified with the
`herdr` skill's procedure, report the problem; do not target a different
session or fall back to tmux.

## Run the stages in order

| Stage | Required result |
|---|---|
| Plan | Inspect the full requested scope, relevant instructions, dependencies, and existing changes; produce an implementation and validation plan before edits. |
| Implement | Apply the plan, preserve unrelated work, and run appropriate checks; report changes and results. |
| Review | Review the resulting diff and validation against the original request and plan; report actionable findings or explicitly confirm no findings. |

Use separate interactive Claude Code sessions. Every stage uses
`--permission-mode bypassPermissions` (bypass mode), including planning and
review. Keep planning and review non-editing through their task instructions;
do not replace bypass with Claude's `plan` permission mode. This setting is for
each worker invocation, not a global default.

Pass the original request, relevant constraints, working directory, and prior
stage's result to the next worker. Wait for successful completion before
starting the next stage. Return review findings to the implementation worker,
then run the review stage again on the corrections before reporting completion.
Do not silently substitute another permission mode; if bypass mode is
unavailable, report it and stop dependent stages.

## Prevent recursive orchestration

Mark each worker's launch instructions and task prompt with
`AGENT_WORKFLOW_STAGE=plan`, `implement`, or `review`. This is a role marker,
not a requirement to change the process environment. A worker assigned one of
these stages must perform that stage directly and must not launch this workflow,
delegate it again, or start another worker, team, or subagent. This worker rule
takes precedence over the environment routing above.

The parent coordinates stages and reports the verified outcome. Bypass mode
does not expand the user's requested task scope.

## Multiplexer hooks

- `tmux-agent-status` hooks are invoked by the harness automatically; never call them directly.

## Claude Teams

- Use the `team-setup` skill only when the user explicitly asks for Claude Code
  Teams or teammates. This workflow never creates teams and does not rely on
  `teammateMode` or `CLAUDE_CODE_SPAWN_BACKEND`.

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
