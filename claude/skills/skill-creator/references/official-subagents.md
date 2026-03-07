# Claude Code Subagents - Official Documentation (SSOT)

> Source: https://code.claude.com/docs/en/sub-agents

## Overview

Subagents are specialized AI assistants that handle specific types of tasks. Each subagent runs in its own context window with a custom system prompt, specific tool access, and independent permissions.

## Subagent File Format

YAML frontmatter for configuration, followed by system prompt in Markdown:

```markdown
---
name: code-reviewer
description: Reviews code for quality and best practices
tools: Read, Glob, Grep
model: sonnet
---

You are a code reviewer. When invoked, analyze the code and provide
specific, actionable feedback on quality, security, and best practices.
```

## Where Subagents Live

| Location                     | Scope                   | Priority    |
|:-----------------------------|:------------------------|:------------|
| `--agents` CLI flag          | Current session         | 1 (highest) |
| `.claude/agents/`            | Current project         | 2           |
| `~/.claude/agents/`          | All your projects       | 3           |
| Plugin's `agents/` directory | Where plugin is enabled | 4 (lowest)  |

## Supported Frontmatter Fields

| Field             | Required | Description                                                             |
|:------------------|:---------|:------------------------------------------------------------------------|
| `name`            | Yes      | Unique identifier using lowercase letters and hyphens                   |
| `description`     | Yes      | When Claude should delegate to this subagent                            |
| `tools`           | No       | Tools the subagent can use. Inherits all tools if omitted               |
| `disallowedTools` | No       | Tools to deny, removed from inherited or specified list                 |
| `model`           | No       | `sonnet`, `opus`, `haiku`, or `inherit`. Defaults to `inherit`          |
| `permissionMode`  | No       | `default`, `acceptEdits`, `dontAsk`, `bypassPermissions`, or `plan`     |
| `maxTurns`        | No       | Maximum number of agentic turns                                         |
| `skills`          | No       | Skills to load into context at startup (full content injected)          |
| `mcpServers`      | No       | MCP servers available to this subagent                                  |
| `hooks`           | No       | Lifecycle hooks scoped to this subagent                                 |
| `memory`          | No       | Persistent memory scope: `user`, `project`, or `local`                  |
| `background`      | No       | `true` = always run as background task. Default: `false`                |
| `isolation`       | No       | `worktree` = run in temporary git worktree                              |

## Model Options

- `sonnet`: Balanced capability and speed (default for most tasks)
- `opus`: Complex reasoning, architecture decisions
- `haiku`: Fast, low-latency (search, classification)
- `inherit`: Same model as main conversation (default if omitted)

## Built-in Subagents

| Agent             | Model    | Tools     | Purpose                              |
|:------------------|:---------|:----------|:-------------------------------------|
| Explore           | Haiku    | Read-only | File discovery, code search          |
| Plan              | Inherit  | Read-only | Codebase research for planning       |
| general-purpose   | Inherit  | All       | Complex multi-step tasks             |
| Bash              | Inherit  | -         | Running terminal commands            |
| statusline-setup  | Sonnet   | -         | Status line configuration            |
| Claude Code Guide | Haiku    | -         | Questions about Claude Code features |

## Persistent Memory

| Scope     | Location                                      | Use when                                          |
|:----------|:----------------------------------------------|:--------------------------------------------------|
| `user`    | `~/.claude/agent-memory/<name>/`              | Learnings across all projects                     |
| `project` | `.claude/agent-memory/<name>/`                | Project-specific, shareable via version control   |
| `local`   | `.claude/agent-memory-local/<name>/`          | Project-specific, not version controlled          |

When memory is enabled:
- System prompt includes instructions for reading/writing to memory directory
- First 200 lines of `MEMORY.md` are included in system prompt
- Read, Write, Edit tools are automatically enabled

## Key Design Principles

- **Design focused subagents**: each should excel at one specific task
- **Write detailed descriptions**: Claude uses the description to decide when to delegate
- **Limit tool access**: grant only necessary permissions (least privilege)
- **Check into version control**: share project subagents with your team

## Common Tool Patterns

| Pattern          | tools                                  | Use case                                |
|:-----------------|:---------------------------------------|:----------------------------------------|
| Read-only        | `Read, Grep, Glob`                     | Code review, analysis, documentation    |
| Explore + Execute| `Read, Grep, Glob, Bash`              | Test running, builds, CLI tools         |
| Code modifier    | `Read, Edit, Write, Grep, Glob, Bash`  | Bug fixes, feature implementation       |
| Full access      | (omit - inherits all)                  | Complex orchestration                   |

## Subagent vs Main Conversation

Use **main conversation** when:
- Task needs frequent back-and-forth
- Multiple phases share context
- Quick, targeted change
- Latency matters

Use **subagents** when:
- Task produces verbose output
- You want tool restrictions
- Work is self-contained

## Hooks in Subagents

Subagents support `PreToolUse`, `PostToolUse`, and `Stop` hook events in frontmatter. `Stop` hooks are converted to `SubagentStop` at runtime.

Project-level hooks can respond to `SubagentStart` and `SubagentStop` events with matchers for specific agent types.
