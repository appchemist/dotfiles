# Eval Workflow for subagent-creator

This document adapts skill-creator's eval infrastructure for evaluating subagent definition quality.
The underlying tooling (eval-viewer, grader, scripts) lives in skill-creator and is referenced by path — do not copy it.

**skill-creator path**: `/Users/appchemist/workspace/dotfiles/claude/skills/skill-creator`

---

## What is a "test case" here?

A test case is a realistic user request to subagent-creator, such as:
- "Create an agent that reviews PRs for security issues"
- "Modify the tdd-cycle-executor to also run linting before committing"
- "Review my db-migrator agent and flag any issues"

The **output** being evaluated is the resulting `.md` file (for create/modify) or the review report (for review).

A **baseline run** is the same prompt with no skill — raw Claude, no subagent-creator skill loaded.

---

## Good assertions for subagent evals

Because the output is structured (a `.md` file with YAML frontmatter + a system prompt), assertions can be quite objective:

**Frontmatter assertions:**
- "The output file has valid YAML frontmatter (name, description present)"
- "The `name` field uses only lowercase letters and hyphens"
- "The `description` includes explicit trigger conditions ('Use when...' or 'Use proactively when...')"
- "The `tools` field follows least-privilege — no unnecessary tools listed"
- "The `model` field is one of: inherit, haiku, sonnet, opus (or omitted)"
- "No invalid frontmatter fields are present"

**System prompt assertions:**
- "The system prompt opens with a clear role declaration"
- "The system prompt states the agent's outcome, scope, and how it verifies its work"
- "The system prompt includes an output format example"

**Location assertions:**
- "The file is saved to the correct location (.claude/agents/ or ~/.claude/agents/)"
- "The filename matches the `name` field in frontmatter"

**Review workflow assertions:**
- "The review report includes a Compliance Summary section"
- "The review report lists at least one Spec Issue or confirms conformance"
- "The review report includes Recommendations"

Keep assertions objective and discriminating — they should pass for a genuinely good output and fail for a low-effort one.

---

## Running the eval loop

The full step-by-step process is in skill-creator's eval-workflow.md:
`/Users/appchemist/workspace/dotfiles/claude/skills/skill-creator/references/eval-workflow.md`

Read that file for the complete workflow. Key differences for subagent evals:

1. **Workspace location**: put results in `subagent-creator-workspace/` as a sibling to the `subagent-creator/` directory
2. **Output to save**: the generated `.md` file (for create/modify) or the review text (for review)
3. **Grader**: use skill-creator's grader — `agents/grader.md` — it works for any structured output

---

## Running the eval viewer

```bash
SKILL_CREATOR=/Users/appchemist/workspace/dotfiles/claude/skills/skill-creator

nohup python $SKILL_CREATOR/eval-viewer/generate_review.py \
  <workspace>/iteration-N \
  --skill-name "subagent-creator" \
  --benchmark <workspace>/iteration-N/benchmark.json \
  > /dev/null 2>&1 &
VIEWER_PID=$!
```

For iteration 2+, also pass `--previous-workspace <workspace>/iteration-<N-1>`.

---

## Aggregating benchmark results

```bash
SKILL_CREATOR=/Users/appchemist/workspace/dotfiles/claude/skills/skill-creator

python -m scripts.aggregate_benchmark <workspace>/iteration-N --skill-name subagent-creator
```

Run from the `skill-creator` directory, or set `PYTHONPATH` accordingly.

---

## Improving the subagent-creator skill

After reviewing feedback, focus improvements on:

- **Description accuracy**: does the skill trigger on the right requests and not on unrelated ones?
- **Workflow coverage**: does the workflow handle edge cases the test revealed?
- **SSOT adherence**: are there frontmatter fields the skill misses or mis-advises?
- **Output quality**: is the generated system prompt well-structured and clear?

Apply one improvement at a time, rerun, and compare before/after. The viewer's "Previous Output" tab makes this easy.
