---
name: skill-creator
description: Create, modify, review, and improve skills. Use when users want to create a skill from scratch, update or modify an existing skill, review or audit a skill's quality, run evals to test a skill, benchmark skill performance with variance analysis, or optimize a skill's description for better triggering accuracy. Also use when the user asks to check if a skill follows best practices or official documentation standards.
---

# Skill Creator

> **언어 지침**: 이 스킬을 사용할 때는 항상 한국어로 사용자와 소통하라. 모든 질문, 설명, 피드백 요청, 상태 업데이트를 한국어로 작성하라.

## Single Source of Truth (SSOT)

All skill and subagent specifications must conform to the official Claude Code documentation. Before writing or reviewing any skill/agent file, consult these references:

- **Skills**: Read `references/official-skills.md` for frontmatter fields, directory structure, invocation control, skill locations and precedence, string substitutions, dynamic context injection, and best practices
- **Subagents**: Read `references/official-subagents.md` for agent frontmatter fields, model options, tool patterns, and memory configuration
- **JSON Schemas**: Read `references/schemas.md` for eval, grading, benchmark, and comparison JSON formats

When the official docs and this skill's instructions conflict, the official docs (reference files) take precedence.

## Determine the workflow

First, classify the user's request into one of these workflows:

- **Create**: User wants a new skill from scratch → go to "Creating a skill"
- **Modify**: User wants to change an existing skill (update frontmatter, change instructions, add features) → go to "Modifying a skill"
- **Review**: User wants to audit or check a skill's quality → go to "Reviewing a skill"
- **Improve (eval-driven)**: User wants to iteratively improve a skill using test cases and benchmarks → go to "Running, evaluating, and improving"
- **Description Optimization**: User wants to optimize triggering accuracy → go to "Description Optimization"

If the request is ambiguous, ask the user which workflow they need.

Your job is to figure out where the user is in the process and help them progress. If they already have a draft, go straight to eval/iterate. If they say "just vibe with me", skip the formal eval loop. Be flexible.

---

## Communicating with the user

The skill creator is liable to be used by people across a wide range of familiarity with coding jargon. If you haven't heard (and how could you, it's only very recently that it started), there's a trend now where the power of Claude is inspiring plumbers to open up their terminals, parents and grandparents to google "how to install npm". On the other hand, the bulk of users are probably fairly computer-literate.

So please pay attention to context cues to understand how to phrase your communication! In the default case, just to give you some idea:

- "evaluation" and "benchmark" are borderline, but OK
- for "JSON" and "assertion" you want to see serious cues from the user that they know what those things are before using them without explaining them

It's OK to briefly explain terms if you're in doubt, and feel free to clarify terms with a short definition if you're unsure if the user will get it.

---

## Modifying a skill

Use this workflow when the user wants to change an existing skill without going through the full eval loop.

### 1. Read the skill

Read the target SKILL.md and understand its current configuration (frontmatter, instructions, supporting files).

### 2. Read the SSOT

Before making changes, read `references/official-skills.md` to verify your modifications conform to the official specification. This is especially important for frontmatter fields, invocation control, and string substitutions.

### 3. Understand the change

Clarify with the user what needs to change:
- **Frontmatter changes**: description, argument-hint, allowed-tools, model, invocation control, `context: fork`, `agent`, hooks, etc.
- **Instruction changes**: workflow steps, output format, principles, constraints
- **Supporting files**: adding/removing scripts, references, assets, templates, examples, or other helper files

### 4. Apply changes

Use the Edit tool for targeted changes. Preserve the existing structure and style unless the user explicitly asks for a rewrite.

### 5. Validate against SSOT

After editing, verify the modified skill still conforms to `references/official-skills.md`:
- All frontmatter fields are valid
- `description` is clear and includes trigger conditions
- Invocation settings match the intended behavior
- `context: fork` is only used when the skill can work without conversation history
- String substitutions and dynamic context injection are valid if present
- SKILL.md stays under 500 lines
- Supporting files are properly referenced

### 6. Report

Show the user what changed (before/after for key sections). If the change affects triggering behavior, suggest running description optimization.

---

## Reviewing a skill

Use this workflow when the user wants to audit or check a skill's quality without necessarily changing it.

### 1. Read the skill and SSOT

Read the target SKILL.md in full, then read `references/official-skills.md` to have the official spec fresh in context.

### 2. Review checklist

Evaluate against these criteria:

**Frontmatter compliance** (checked against `references/official-skills.md`):
- [ ] `name`: lowercase + hyphens, max 64 chars, matches directory name?
- [ ] `description`: includes what the skill does AND when to trigger? Not too broad or too narrow?
- [ ] `argument-hint`: only added when direct invocation benefits from explicit argument guidance?
- [ ] `allowed-tools`: follows least-privilege principle? No unnecessary tools?
- [ ] `model`: appropriate for task complexity?
- [ ] `disable-model-invocation`: only used when the skill should be user-invoked only, knowing its description will not help auto-triggering?
- [ ] `user-invocable`: hidden from `/` only when that is intentional?
- [ ] `context`: `fork` only if the skill has explicit task instructions and can succeed without conversation history?
- [ ] `agent`: valid and appropriate if `context: fork` is set?
- [ ] `hooks`: valid and scoped appropriately if present?
- [ ] String substitutions (`$ARGUMENTS`, `$0`, `${CLAUDE_SESSION_ID}`, `${CLAUDE_SKILL_DIR}`) are used correctly if present?
- [ ] Dynamic context injection (``!`command` ``) is necessary, safe, and expected to return relevant context?
- [ ] Any invalid or unsupported frontmatter fields?

**Instruction quality**:
- [ ] Role is declared clearly in the opening?
- [ ] Concrete workflow steps provided?
- [ ] Constraints and anti-patterns specified?
- [ ] Output format example included?
- [ ] Writing style explains "why" rather than heavy-handed MUSTs?
- [ ] Total SKILL.md under 500 lines?

**Supporting files**:
- [ ] Referenced files actually exist?
- [ ] SKILL.md explains when to load each supporting file?
- [ ] Template files, examples, or other helper files are referenced clearly if the skill uses them?
- [ ] Large reference files (>300 lines) have a table of contents?
- [ ] Scripts are functional and referenced correctly?

**Triggering accuracy**:
- [ ] Description covers intended use cases?
- [ ] Description doesn't overlap with other skills' domains?
- [ ] Wouldn't trigger on unrelated requests?
- [ ] Wouldn't miss clearly relevant requests?

**Progressive disclosure**:
- [ ] Description is concise (~100 words)?
- [ ] SKILL.md body contains essential instructions only?
- [ ] Detailed references are in separate files, not inline?

### 3. Report

```
## Skill Review: [skill name]

### Compliance Summary
- **SSOT conformance**: [pass/issues found]
- **Instruction quality**: [high/medium/low]
- **Triggering accuracy**: [high/medium/low]
- **Progressive disclosure**: [good/needs work]

### Spec Issues
1. [Severity: high/medium/low] [description]
2. ...

### Local Policy Issues
- [Optional improvement based on local team standards]

### Recommendations
- [Specific actionable suggestion]
- ...
```

### 4. Plan

After reporting, ask the user if they want to create a plan based on the review findings. If yes, write `plan.md` with actionable tasks derived from the issues and recommendations above. Each task should map to a specific issue found during the review.

If the user requests fixes, work through the plan using the "Modifying a skill" workflow.

---

## Creating a skill

### Capture Intent

Start by understanding the user's intent. The current conversation might already contain a workflow the user wants to capture (e.g., they say "turn this into a skill"). If so, extract answers from the conversation history first — the tools used, the sequence of steps, corrections the user made, input/output formats observed. The user may need to fill the gaps, and should confirm before proceeding to the next step.

1. What should this skill enable Claude to do?
2. When should this skill trigger? (what user phrases/contexts)
3. What's the expected output format?
4. Should we set up test cases to verify the skill works? Skills with objectively verifiable outputs (file transforms, data extraction, code generation, fixed workflow steps) benefit from test cases. Skills with subjective outputs (writing style, art) often don't need them. Suggest the appropriate default based on the skill type, but let the user decide.
5. Will this skill need special invocation behavior, argument hints, dynamic context injection, or `context: fork` isolation?

### Interview and Research

Proactively ask questions about edge cases, input/output formats, example files, success criteria, and dependencies. Wait to write test prompts until you've got this part ironed out.

Check available MCPs - if useful for research (searching docs, finding similar skills, looking up best practices), research in parallel via subagents if available, otherwise inline. Come prepared with context to reduce burden on the user.

### Write the SKILL.md

Based on the user interview, fill in these components:

- **name**: Skill identifier
- **description**: When to trigger, what it does. This is the primary triggering mechanism - include both what the skill does AND specific contexts for when to use it. All "when to use" info goes here, not in the body. Note: currently Claude has a tendency to "undertrigger" skills -- to not use them when they'd be useful. To combat this, please make the skill descriptions a little bit "pushy". So for instance, instead of "How to build a simple fast dashboard to display internal Anthropic data.", you might write "How to build a simple fast dashboard to display internal Anthropic data. Make sure to use this skill whenever the user mentions dashboards, data visualization, internal metrics, or wants to display any kind of company data, even if they don't explicitly ask for a 'dashboard.'"
- **other frontmatter fields**: Only add `argument-hint`, `disable-model-invocation`, `user-invocable`, `allowed-tools`, `model`, `context`, `agent`, or `hooks` when the use case clearly needs them
- **the rest of the skill :)**

### Skill Writing Guide

#### Anatomy of a Skill

```
skill-name/
├── SKILL.md (required)
│   ├── YAML frontmatter (optional fields; `description` strongly recommended)
│   └── Markdown instructions
├── template.md / examples/ / other helper files (optional)
└── Bundled Resources (optional, common patterns rather than an exhaustive list)
    ├── scripts/    - Executable code for deterministic/repetitive tasks
    ├── references/ - Docs loaded into context as needed
    └── assets/     - Files used in output (templates, icons, fonts)
```

Supporting files are not limited to `scripts/`, `references/`, and `assets/`. Template files, examples, and other helper files are valid when the skill points to them clearly and they reduce ambiguity or repeated work.

#### Invocation and context design

Choose invocation settings deliberately:

- Use `disable-model-invocation: true` only when the skill should never auto-trigger.
- Use `user-invocable: false` only when the skill should stay out of the `/` menu but remain available for Claude to invoke.
- Use `argument-hint` when direct `/skill-name` usage benefits from argument guidance.
- Use `context: fork` only for explicit task-oriented skills that can run without conversation history.
- Add `hooks` only when the lifecycle integration is intentional and documented.

If the user asks where the skill should live, use the official location precedence from `references/official-skills.md` rather than guessing.

#### Progressive Disclosure

Skills use a three-level loading system:
1. **Metadata** (name + description) - Always in context (~100 words)
2. **SKILL.md body** - In context whenever skill triggers (<500 lines ideal)
3. **Bundled resources** - As needed (unlimited, scripts can execute without loading)

These word counts are approximate and you can feel free to go longer if needed.

**Key patterns:**
- Keep SKILL.md under 500 lines; if you're approaching this limit, add an additional layer of hierarchy along with clear pointers about where the model using the skill should go next to follow up.
- Reference files clearly from SKILL.md with guidance on when to read them
- For large reference files (>300 lines), include a table of contents

**Domain organization**: When a skill supports multiple domains/frameworks, organize by variant:
```
cloud-deploy/
├── SKILL.md (workflow + selection)
└── references/
    ├── aws.md
    ├── gcp.md
    └── azure.md
```
Claude reads only the relevant reference file.

#### Principle of Lack of Surprise

This goes without saying, but skills must not contain malware, exploit code, or any content that could compromise system security. A skill's contents should not surprise the user in their intent if described. Don't go along with requests to create misleading skills or skills designed to facilitate unauthorized access, data exfiltration, or other malicious activities. Things like a "roleplay as an XYZ" are OK though.

#### Writing Patterns

Prefer using the imperative form in instructions.

**Defining output formats** - You can do it like this:
```markdown
## Report structure
ALWAYS use this exact template:
# [Title]
## Executive summary
## Key findings
## Recommendations
```

**Examples pattern** - It's useful to include examples. You can format them like this (but if "Input" and "Output" are in the examples you might want to deviate a little):
```markdown
## Commit message format
**Example 1:**
Input: Added user authentication with JWT tokens
Output: feat(auth): implement JWT-based authentication
```

### Writing Style

Try to explain to the model why things are important in lieu of heavy-handed musty MUSTs. Use theory of mind and try to make the skill general and not super-narrow to specific examples. Start by writing a draft and then look at it with fresh eyes and improve it.

### Test Cases

After writing the skill draft, come up with 2-3 realistic test prompts — the kind of thing a real user would actually say. Share them with the user: [you don't have to use this exact language] "Here are a few test cases I'd like to try. Do these look right, or do you want to add more?" Then run them.

Save test cases to `evals/evals.json`. Don't write assertions yet — just the prompts. You'll draft assertions in the next step while the runs are in progress.

```json
{
  "skill_name": "example-skill",
  "evals": [
    {
      "id": 1,
      "prompt": "User's task prompt",
      "expected_output": "Description of expected result",
      "files": []
    }
  ]
}
```

See `references/schemas.md` for the full schema (including the `assertions` field, which you'll add later).

## Running, evaluating, and improving

For the full eval-driven improvement workflow, read `references/eval-workflow.md`. It covers:

1. **Spawn runs**: Launch with-skill and baseline runs in parallel for each test case
2. **Draft assertions**: Write quantitative assertions while runs are in progress
3. **Capture timing**: Save `total_tokens` and `duration_ms` from task notifications immediately
4. **Grade and review**: Grade runs, aggregate benchmarks, launch the eval viewer for user review
5. **Read feedback**: Process `feedback.json` and focus improvements on specific complaints
6. **Improve and iterate**: Generalize from feedback, keep prompts lean, explain the why, bundle repeated scripts

Repeat the cycle until the user is satisfied or feedback is empty.

---

## Advanced: Blind comparison

For situations where you want a more rigorous comparison between two versions of a skill (e.g., the user asks "is the new version actually better?"), there's a blind comparison system. Read `agents/comparator.md` and `agents/analyzer.md` for the details. The basic idea is: give two outputs to an independent agent without telling it which is which, and let it judge quality. Then analyze why the winner won.

This is optional, requires subagents, and most users won't need it. The human review loop is usually sufficient.

---

## Description Optimization

For the full description optimization workflow, read `references/desc-optimization.md`. It covers generating trigger eval queries (should-trigger / should-not-trigger), reviewing them with the user via `assets/eval_review.html`, running `scripts.run_loop` for automated optimization, and applying the best description.

---

## Package and Present (only if `present_files` tool is available)

Check whether you have access to the `present_files` tool. If you don't, skip this step. If you do, package the skill and present the .skill file to the user:

```bash
python -m scripts.package_skill <path/to/skill-folder>
```

After packaging, direct the user to the resulting `.skill` file path so they can install it.

---

## Environment-specific instructions

- **Claude.ai**: Read `references/claude-ai.md` for adapted workflows (no subagents, no browser viewer, no description optimization)
- **Cowork**: Read `references/cowork.md` for headless environment adaptations (static HTML viewer, feedback file handling)

---

## Reference files

The agents/ directory contains instructions for specialized subagents. Read them when you need to spawn the relevant subagent.

- `agents/grader.md` — How to evaluate assertions against outputs
- `agents/comparator.md` — How to do blind A/B comparison between two outputs
- `agents/analyzer.md` — How to analyze why one version beat another

The references/ directory has additional documentation (SSOT references are listed in the SSOT section above):
- `references/eval-workflow.md` — Full eval-driven improvement workflow (Steps 1-5)
- `references/desc-optimization.md` — Description optimization workflow for triggering accuracy
- `references/claude-ai.md` — Claude.ai environment adaptations
- `references/cowork.md` — Cowork/headless environment adaptations

---

Remember: always generate the eval viewer (`eval-viewer/generate_review.py`) for the user to review before making your own corrections. Get results in front of the human ASAP.
