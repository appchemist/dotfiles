---
name: subagent-creator
description: "Create, modify, review, and delete Claude Code subagent definition files. Use when the user wants to create a new subagent, update an existing subagent's configuration or system prompt, audit a subagent's quality, or remove a subagent. Also use when the user mentions agent files, agent frontmatter, or asks about subagent best practices."
allowed-tools: Read, Write, Edit, Glob, Bash, WebFetch
---

# Subagent Creator

> **Language policy**: Always communicate with the user in Korean when using this skill.

Read `references/official-subagents.md` as SSOT before any work. When the official docs and this skill's instructions conflict, `references/official-subagents.md` takes precedence.

## Determine The Workflow

Classify the user's request:
- **Create**: create a new subagent -> go to "Create Workflow"
- **Modify**: update an existing subagent -> go to "Modify Workflow"
- **Review**: audit a subagent's quality -> go to "Review Workflow"
- **Delete**: remove a subagent -> go to "Delete Workflow"

---

## Modify Workflow

### 1. Read The Target Agent
Read the existing `.md` file and understand its current configuration.

### 2. Read The SSOT
Read `references/official-subagents.md` before editing so the changes remain aligned with the official subagent spec.

### 3. Apply The Change
Use the Edit tool for targeted changes. Preserve the existing structure and style unless the user explicitly asks for a rewrite.

### 4. Validate Against The SSOT
After editing, verify that the frontmatter fields and prompt structure still conform to the official spec.

### 5. Report
Show the user the important before/after changes.

---

## Review Workflow

### 1. Read The Target Agent And SSOT

Read the target agent `.md` file from top to bottom. Read this skill's `references/official-subagents.md` first, then fetch `https://code.claude.com/docs/en/sub-agents` to check for discrepancies. If the two sources differ, ask the user which to follow.

### 2. Checklist

**Frontmatter**:
- [ ] `name`: lowercase + hyphens, and clearly describes the job?
- [ ] `description`: specific enough for delegation, neither too broad nor too narrow?
- [ ] `tools`: follows least privilege? If omitted, is inheriting all tools intentional?
- [ ] `disallowedTools`: removes only the tools that should actually be denied, without conflicting with `tools`?
- [ ] `model`: appropriate for the task? Is the choice among `inherit`, `haiku`, `sonnet`, and `opus` intentional?
- [ ] `permissionMode`: chosen deliberately with the right risk level among `default`, `acceptEdits`, `dontAsk`, `bypassPermissions`, and `plan`?
- [ ] `maxTurns`: used only when a turn limit is actually helpful?
- [ ] `skills`: only the necessary skills are injected, and every referenced skill actually exists?
- [ ] `mcpServers`: only the MCP servers the agent really needs are declared?
- [ ] `memory`: is the scope among `user`, `project`, and `local` correct, and is the automatic `Read`, `Write`, `Edit` grant accounted for?
- [ ] `background`: is there a clear reason to always run in the background?
- [ ] `isolation`: is `worktree` isolation appropriate for the task?
- [ ] `hooks`: are only valid lifecycle hooks used?
- [ ] are there no invalid or unsupported fields?

**System prompt**:
- [ ] is the role clear in the opening sentence?
- [ ] are concrete workflow steps provided?
- [ ] are prohibitions or safety boundaries stated when needed?
- [ ] is an output format example included?

**Delegation accuracy**:
- [ ] does the description cover the intended use cases?
- [ ] does it avoid overlapping too heavily with other agents?
- [ ] is it narrow enough that work better handled in the main conversation will not be delegated away?

**Operational quality**:
- [ ] does the file location match the real use case among session `--agents`, project `.claude/agents/`, user `~/.claude/agents/`, and plugin `agents/`?
- [ ] is the same name not shadowed by a higher-priority location (session > project > user > plugin)?
- [ ] is a plugin-provided agent or session override not taking precedence over the agent being reviewed?
- [ ] if the agent is meant to be shared, is the version-control strategy clear?

### 3. Report Format
```
## Agent Review: [name]
### Compliance Summary
- **SSOT conformance**: [pass/issues found]
- **Prompt quality**: [high/medium/low]
- **Delegation accuracy**: [high/medium/low]

### Spec Issues
1. [Severity: high/medium/low] [description]

### Local Policy Issues
- [Optional improvement based on local standards]

### Recommendations
- [suggestion]
```

### 4. Plan

After reporting, ask the user if they want to create a plan based on the review findings. If yes, write `plan.md` with actionable tasks derived from the issues and recommendations above. Each task should map to a specific issue found during the review.

If the user requests fixes, work through the plan using the "Modify Workflow".

---

## Delete Workflow

1. Confirm the target agent file and get user confirmation before deleting it.
2. Delete the agent `.md` file.
3. If related memory directories exist, mention them as well: `~/.claude/agent-memory/<name>/`, `.claude/agent-memory/<name>/`, `.claude/agent-memory-local/<name>/`
4. Report the deletion result.

---

## Create Workflow

### 1. Gather Requirements

Ask for the following only when they are unclear:

- **Purpose**: what specific job should this agent own?
- **Scope**: should it be used in one project or across projects?
  - Session override: the `--agents` CLI flag has the highest priority, but this workflow produces file-based agents by default
  - Project: `.claude/agents/` (higher priority, version-controllable)
  - User: `~/.claude/agents/` (available across all projects)
  - Plugin: the plugin `agents/` directory (lower priority, only applies when the plugin is enabled)

Do not confuse location with precedence. Where you create the file and which definition wins when the same name exists in multiple places are separate questions.

### 2. Check Existing Agents

```bash
ls .claude/agents/ 2>/dev/null
ls ~/.claude/agents/ 2>/dev/null
```

If an agent with the same name already exists, get user confirmation before overwriting it. If behavior is not what the user expects, suspect `--agents` CLI overrides or plugin-provided agents shadowing the file-based definition.

When the final name candidate is chosen, check again whether the same name already exists. Session `--agents` overrides and plugin agents may not be visible through local file searches, so ask the user when collision risk is plausible.

### 3. Design The Agent

**name** (lowercase + hyphens):
- choose a name that clearly describes the job
- examples: `test-runner`, `api-reviewer`, `db-migrator`
- avoid candidates that collide with built-in subagents or existing agents
- check the built-in subagent list in `references/official-subagents.md` and consider collisions across project, user, plugin, and session scopes
- if shadowing is not intentional, choose a more specific name
- if shadowing is intentional, explicitly confirm with the user why it is needed

**description** (most important):
- this is how Claude decides when to delegate to the agent
- include explicit trigger conditions such as "Use proactively when..." or "Use when the user..."
- examples and context improve delegation accuracy

**tools** (least privilege):
- read-only: `Read, Grep, Glob`
- explore + execute: `Read, Grep, Glob, Bash`
- code modification: `Read, Edit, Write, Grep, Glob, Bash`
- full access: omit `tools` entirely to inherit all tools

For all other frontmatter fields (`disallowedTools`, `model`, `permissionMode`, `maxTurns`, `memory`, `skills`, `mcpServers`, `background`, `isolation`, `hooks`), refer to `references/official-subagents.md`. Key points to remember:
- `model` defaults to `inherit` if omitted
- `memory` auto-enables `Read`, `Write`, `Edit` — account for this in tool design
- Standard memory guidance is auto-injected — do not duplicate it, but custom memory instructions are encouraged

### 4. Write The System Prompt

Use a high-quality system prompt structure like this:

```markdown
You are a [clear role description].

## Workflow / Your Task

1. [first step]
2. [second step]
...

## Core Principles

- [principle 1]
- [principle 2]

## Output Format

[example output structure]
```

**Good system prompt principles**:
- declare the role clearly in the opening sentence
- provide concrete workflow steps
- state prohibitions when needed
- include an output format example

### 5. Consider Memory Usage

The standard memory guidance (directory paths, MEMORY.md curation, save/don't-save rules) is auto-injected — do not duplicate it. Custom memory instructions (e.g., what domain knowledge to record) are encouraged.

What you need to decide directly is mostly:

- which scope fits best: `user`, `project`, or `local`
- whether the agent handles stable patterns worth preserving across sessions
- whether the rest of the tool design still makes sense after `memory` auto-enables `Read`, `Write`, and `Edit`

Use these heuristics:

- `user`: save personal patterns reused across multiple projects
- `project`: save project rules, structure, and recurring patterns that the team should share
- `local`: save project-specific memory that should not be version-controlled

Only store stable, reusable information in memory. Do not treat session-specific work or unverified guesses as memory-worthy.

### 6. Create The File

```
<target-dir>/<agent-name>.md
```

Template:

```markdown
---
name: <name>
description: "<description>"
[tools: <tools>]
[disallowedTools: <tools>]
model: <model>
[permissionMode: <mode>]
[maxTurns: <number>]
[memory: <scope>]
[skills:
  - <skill-name>]
[mcpServers:
  - <server-name>]
[background: true]
[isolation: worktree]
[hooks: ...]
---

<system-prompt>
```

For a full-access agent, omit the `tools` field entirely. Do not leave an empty value or placeholder behind.

### 7. Report Completion

- the created file path
- a summary of the key settings
- how to use the agent, including a direct invocation example if useful
- a reminder to reload with `/agents` when needed

## Reference Patterns

See `references/official-subagents.md` "Tool patterns" section for common patterns (read-only, explore+execute, code modifier, full access).
