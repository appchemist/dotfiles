# Claude Code Subagents Reference

Canonical source: `https://code.claude.com/docs/en/sub-agents`

Use this file as the local SSOT summary for `subagent-creator`. If this summary and the official docs diverge, the official docs win.

## File format

Subagents use YAML frontmatter followed by a Markdown system prompt.

```markdown
---
name: code-reviewer
description: Reviews code for quality and best practices
tools: Read, Glob, Grep
model: sonnet
---

You are a code reviewer.
```

## Where subagents live

- `--agents` CLI flag: current session, highest priority
- `.claude/agents/`: current project
- `~/.claude/agents/`: all projects for the current user
- Plugin `agents/` directory: lowest priority

## Supported frontmatter fields

- `name`: required, lowercase letters and hyphens only
- `description`: required, tells Claude when to delegate
- `tools`: optional, allowed tool list; if omitted, inherits all tools
- `disallowedTools`: optional, removes tools from inherited or specified list
- `model`: optional, one of `inherit`, `haiku`, `sonnet`, `opus`
- `permissionMode`: optional, one of `default`, `acceptEdits`, `dontAsk`, `bypassPermissions`, `plan`
- `maxTurns`: optional maximum number of agentic turns
- `skills`: optional skill list; full skill contents are injected into context
- `mcpServers`: optional MCP server list
- `hooks`: optional lifecycle hooks
- `memory`: optional, one of `user`, `project`, `local`
- `background`: optional, `true` means always run as a background task
- `isolation`: optional, `worktree` runs in a temporary git worktree

## Model guidance

- `haiku`: fast search, classification, lightweight tasks
- `sonnet`: default choice for most analysis and coding tasks
- `opus`: complex reasoning, architecture, difficult judgment
- `inherit`: use the main conversation model

## Built-in subagents

These names already exist in Claude Code and should be treated as collision risks for custom subagents:

- `Explore`
- `Plan`
- `general-purpose`
- `Bash`
- `statusline-setup`
- `Claude Code Guide`

Avoid reusing these names unless the user explicitly wants to shadow an existing agent and understands the precedence rules.

## Memory behavior

- `user`: `~/.claude/agent-memory/<name>/`
- `project`: `.claude/agent-memory/<name>/`
- `local`: `.claude/agent-memory-local/<name>/`

When memory is enabled:

- Claude Code automatically injects memory usage guidance into the system prompt
- The first 200 lines of `MEMORY.md` are included in the prompt
- `Read`, `Write`, and `Edit` are automatically enabled

The standard memory guidance (directory paths, MEMORY.md curation, save/don't-save rules) is auto-injected and should not be duplicated. Custom memory instructions (e.g., what domain knowledge to record) are encouraged — include them directly in the agent's system prompt.

## Tool patterns

- Read-only: `Read, Grep, Glob`
- Explore + execute: `Read, Grep, Glob, Bash`
- Code modifier: `Read, Edit, Write, Grep, Glob, Bash`
- Full access: omit `tools` to inherit all tools

Use least privilege by default. If `memory` is enabled, account for the automatic `Read`, `Write`, `Edit` grant.

## Design principles

- Keep each subagent focused on one job
- Write `description` for delegation accuracy, not just for human readability
- Prefer restrictive tool sets unless orchestration genuinely needs full access
- Use subagents when work is self-contained, verbose, or benefits from tool restrictions
- Use the main conversation when the task needs frequent back-and-forth or shared context

## Hooks

- Supported hook keys include `PreToolUse`, `PostToolUse`, and `Stop`
- `Stop` is converted to `SubagentStop` at runtime
