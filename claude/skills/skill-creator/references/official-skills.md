# Claude Code Skills - Official Documentation (SSOT)

> Source: https://code.claude.com/docs/en/skills

## Overview

Skills extend what Claude can do. Create a `SKILL.md` file with instructions, and Claude adds it to its toolkit. Claude uses skills when relevant, or you can invoke one directly with `/skill-name`.

Skills follow the [Agent Skills](https://agentskills.io) open standard.

## Skill Directory Structure

Each skill is a directory with `SKILL.md` as the entrypoint:

```
my-skill/
├── SKILL.md           # Main instructions (required)
├── template.md        # Template for Claude to fill in
├── examples/
│   └── sample.md      # Example output showing expected format
└── scripts/
    └── validate.sh    # Script Claude can execute
```

## Where Skills Live

| Location   | Path                                     | Applies to                     |
|:-----------|:-----------------------------------------|:-------------------------------|
| Enterprise | See managed settings                     | All users in your organization |
| Personal   | `~/.claude/skills/<skill-name>/SKILL.md` | All your projects              |
| Project    | `.claude/skills/<skill-name>/SKILL.md`   | This project only              |
| Plugin     | `<plugin>/skills/<skill-name>/SKILL.md`  | Where plugin is enabled        |

When skills share the same name across levels, higher-priority locations win: enterprise > personal > project.

## Frontmatter Reference

All fields are optional. Only `description` is recommended.

| Field                      | Required    | Description                                                                                                                    |
|:---------------------------|:------------|:-------------------------------------------------------------------------------------------------------------------------------|
| `name`                     | No          | Display name. If omitted, uses directory name. Lowercase letters, numbers, hyphens (max 64 chars).                             |
| `description`              | Recommended | What the skill does and when to use it. Claude uses this to decide when to apply the skill.                                    |
| `argument-hint`            | No          | Hint shown during autocomplete. Example: `[issue-number]` or `[filename] [format]`.                                           |
| `disable-model-invocation` | No          | `true` = only user can invoke. Default: `false`.                                                                               |
| `user-invocable`           | No          | `false` = hide from `/` menu, only Claude invokes. Default: `true`.                                                            |
| `allowed-tools`            | No          | Tools Claude can use without asking permission when skill is active.                                                           |
| `model`                    | No          | Model to use when skill is active.                                                                                             |
| `context`                  | No          | `fork` = run in a forked subagent context.                                                                                     |
| `agent`                    | No          | Which subagent type when `context: fork`. Options: `Explore`, `Plan`, `general-purpose`, or custom agent name.                 |
| `hooks`                    | No          | Hooks scoped to this skill's lifecycle.                                                                                        |

## String Substitutions

| Variable               | Description                                    |
|:------------------------|:-----------------------------------------------|
| `$ARGUMENTS`            | All arguments passed when invoking the skill   |
| `$ARGUMENTS[N]` / `$N` | Access specific argument by 0-based index      |
| `${CLAUDE_SESSION_ID}`  | Current session ID                             |
| `${CLAUDE_SKILL_DIR}`   | Directory containing the skill's SKILL.md file |

## Invocation Control

| Frontmatter                      | User can invoke | Claude can invoke | When loaded into context                                     |
|:---------------------------------|:----------------|:------------------|:-------------------------------------------------------------|
| (default)                        | Yes             | Yes               | Description always in context, full skill loads when invoked |
| `disable-model-invocation: true` | Yes             | No                | Description not in context, full skill loads when you invoke |
| `user-invocable: false`          | No              | Yes               | Description always in context, full skill loads when invoked |

## Types of Skill Content

**Reference content**: Knowledge Claude applies to current work (conventions, patterns, style guides). Runs inline.

**Task content**: Step-by-step instructions for a specific action. Often use `disable-model-invocation: true`.

## Progressive Disclosure (3-level loading)

1. **Metadata** (name + description) - Always in context (~100 words)
2. **SKILL.md body** - In context whenever skill triggers (<500 lines ideal)
3. **Bundled resources** - As needed (unlimited, scripts can execute without loading)

Keep SKILL.md under 500 lines. Move detailed reference material to separate files.

## Dynamic Context Injection

The `` !`command` `` syntax runs shell commands before skill content is sent to Claude:

```yaml
---
name: pr-summary
description: Summarize changes in a pull request
context: fork
agent: Explore
---

## Pull request context
- PR diff: !`gh pr diff`
- PR comments: !`gh pr view --comments`
```

## Running Skills in a Subagent

Add `context: fork` to run in isolation. The skill content becomes the prompt driving the subagent. It won't have access to conversation history.

`context: fork` only makes sense for skills with explicit instructions (not guidelines).

## Description Writing Best Practices

- Include both what the skill does AND specific contexts for when to use it
- Make descriptions slightly "pushy" to combat undertriggering
- Include keywords users would naturally say
- Example: Instead of "How to build a dashboard", write "How to build a dashboard. Use whenever the user mentions dashboards, data visualization, internal metrics, or wants to display any kind of data, even if they don't explicitly ask for a 'dashboard.'"

## Troubleshooting

- **Skill not triggering**: Check description keywords, verify with `What skills are available?`, try `/skill-name` directly
- **Skill triggers too often**: Make description more specific, add `disable-model-invocation: true`
- **Claude doesn't see all skills**: Descriptions may exceed character budget (2% of context window, fallback 16,000 chars). Check with `/context`