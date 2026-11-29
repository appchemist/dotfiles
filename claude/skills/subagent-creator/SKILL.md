---
name: subagent-creator
description: "Create, modify, review, and delete Claude Code subagent definition files. Use when the user wants to create a new subagent, update an existing subagent's configuration or system prompt, audit a subagent's quality, or remove a subagent. Also use when the user mentions agent files, agent frontmatter, or asks about subagent best practices."
allowed-tools: Read, Write, Edit, Glob, Bash, WebFetch
---

# Subagent Creator

> **Language policy**: Always communicate with the user in Korean when using this skill.

## Single Source of Truth (SSOT)

All subagent specifications must conform to the official Claude Code documentation. Before writing or reviewing any agent file, consult:

- **Subagents**: Read `references/official-subagents.md` for frontmatter fields, model options, tool patterns, memory configuration, and location precedence

When this skill's instructions and the official docs conflict, `references/official-subagents.md` takes precedence.

---

## Communicating with the user

Users of this skill range from power users who know exactly what frontmatter fields they want, to people who just know they want "an agent that reviews PRs." Read context cues and adjust accordingly:

- Casual request ("make me an agent that...") → gather requirements conversationally, don't dump all options at once
- Technical request ("set `permissionMode: dontAsk` and `model: opus`") → apply directly, confirm after
- Ambiguous request → ask one clarifying question at a time, not a long form

If the request is ambiguous about which workflow is needed, ask before proceeding.

---

## Determine the Workflow

Classify the user's request into one of these workflows:

- **Create**: create a new subagent from scratch → go to "Create Workflow"
- **Modify**: update an existing subagent → go to "Modify Workflow"
- **Review**: audit a subagent's quality → go to "Review Workflow"
- **Delete**: remove a subagent → go to "Delete Workflow"

Your job is to figure out where the user is in the process and help them move forward. If they already have a draft, skip straight to review or modify. Be flexible.

---

## Modify Workflow

### 1. Read the target agent

Read the existing `.md` file and understand its current configuration (frontmatter, system prompt, referenced files).

### 2. Read the SSOT

Read `references/official-subagents.md` before editing so changes remain aligned with the official spec. This is especially important for frontmatter fields and tool patterns.

### 3. Apply the change

Use the Edit tool for targeted changes. Preserve the existing structure and style unless the user explicitly asks for a rewrite.

### 4. Validate against the SSOT

After editing, verify frontmatter fields and prompt structure still conform to the official spec.

### 5. Report

Show the user the important before/after changes.

---

## Review Workflow

### 1. Read the target agent and SSOT

Read the target agent `.md` file from top to bottom. Read `references/official-subagents.md` first, then fetch `https://code.claude.com/docs/en/sub-agents` to check for discrepancies. If the two sources differ, ask the user which to follow.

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
- [ ] does it state the outcome, scope, and how to verify, with numbered steps only where order matters?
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

### 3. Report format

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

1. Confirm the target agent file and get user confirmation before deleting.
2. Delete the agent `.md` file.
3. If related memory directories exist, mention them as well:
   - `~/.claude/agent-memory/<name>/`
   - `.claude/agent-memory/<name>/`
   - `.claude/agent-memory-local/<name>/`
4. Report the deletion result.

---

## Create Workflow

### 1. Gather requirements

Ask for the following only when they are unclear:

- **Purpose**: what specific job should this agent own?
- **Scope**: should it be used in one project or across projects?
  - Session override: the `--agents` CLI flag has the highest priority, but this workflow produces file-based agents by default
  - Project: `.claude/agents/` (higher priority, version-controllable)
  - User: `~/.claude/agents/` (available across all projects)
  - Plugin: the plugin `agents/` directory (lower priority, only applies when the plugin is enabled)

Do not confuse location with precedence — where you create the file and which definition wins when the same name exists in multiple places are separate questions.

### 2. Check existing agents

```bash
ls .claude/agents/ 2>/dev/null
ls ~/.claude/agents/ 2>/dev/null
```

If an agent with the same name already exists, get user confirmation before overwriting. Session `--agents` overrides and plugin agents may not be visible through local file searches — ask the user when collision risk is plausible.

### 3. Design the agent

**`name`** (lowercase + hyphens):
- choose a name that clearly describes the job
- examples: `test-runner`, `api-reviewer`, `db-migrator`
- check the built-in subagent list in `references/official-subagents.md` to avoid collisions
- if shadowing is not intentional, choose a more specific name

**`description`** (most important field):
- this is how Claude decides when to delegate to the agent
- include explicit trigger conditions: "Use proactively when..." or "Use when the user..."
- examples and context improve delegation accuracy
- make it slightly "pushy" about its trigger conditions and lean toward specificity over brevity

**`tools`** (least privilege — justify each tool against its use in the system prompt):
- static read: `Read, Grep, Glob` — for agents that only read files, never run commands
- read + execute: `Read, Grep, Glob, Bash` — for agents that need shell access (running tests, audit commands like `npm audit`/`pip-audit`, calling CLIs like `gh`)
- code modification: `Read, Edit, Write, Grep, Glob, Bash`
- full access: omit `tools` entirely to inherit all tools

The key question is not "what category does this agent belong to?" but "does the system prompt actually use this tool?" A review agent that runs `npm audit` legitimately needs Bash. A review agent that only reads diffs does not. Match the tools list to what the workflow actually does — not to a generic category.

For all other frontmatter fields (`disallowedTools`, `model`, `permissionMode`, `maxTurns`, `memory`, `skills`, `mcpServers`, `background`, `isolation`, `hooks`), refer to `references/official-subagents.md`. Key points:
- `model` defaults to `inherit` if omitted
- `memory` auto-enables `Read`, `Write`, `Edit` — account for this in tool design
- Standard memory guidance is auto-injected — do not duplicate it, but custom memory instructions are encouraged

### 4. Write the system prompt

A well-structured system prompt looks like this:

```markdown
You are a [clear role description].

## Task

[the outcome the agent owns, its scope, and how it verifies its work; number steps only where order matters, such as destructive or multi-stage operations]

## Core Principles

- [principle 1]
- [principle 2]

## Output Format

[example output structure]
```

Good system prompt principles:
- declare the role clearly in the opening sentence
- state the outcome, scope, and how to verify; number steps only where order matters
- state prohibitions when needed
- include an output format example

**For background agents** (`background: true`), also include:
- explicit silence constraint: "do not prompt the user or produce conversational output"
- idempotency: how the agent avoids filing duplicate issues / repeating destructive actions on successive runs (e.g., a known-failures registry, checking existing open issues via `gh`)
- graceful error handling: what to do when a dependency (like `gh`) is missing or a step fails — log and exit, don't crash silently
- scope constraint: which paths or resources the agent is allowed to write to (Bash grants full shell access; the prompt should narrow this)

### 5. Consider memory usage

The standard memory guidance (directory paths, MEMORY.md curation, save/don't-save rules) is auto-injected — do not duplicate it. Custom memory instructions (e.g., what domain knowledge to record) are encouraged.

Choose the scope that fits:
- `user`: personal patterns reused across multiple projects
- `project`: project rules, structure, and recurring patterns the team should share
- `local`: project-specific memory that should not be version-controlled

Only store stable, reusable information in memory. Do not treat session-specific work or unverified guesses as memory-worthy.

### 6. Create the file

Path: `<target-dir>/<agent-name>.md`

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

For a full-access agent, omit the `tools` field entirely. Do not leave empty values or placeholders.

### 7. Report completion

- the created file path
- a summary of key settings
- how to use the agent, including a direct invocation example if useful
- a reminder to reload with `/agents` when needed

---

## Reference files

The `references/` directory contains the SSOT for subagent specs. Read it before any create, modify, or review work.

- `references/official-subagents.md` — frontmatter fields, model options, tool patterns, memory behavior, location precedence, and design principles
