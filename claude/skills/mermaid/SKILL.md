---
name: mermaid
description: >-
  Authoring, editing, or fixing Mermaid diagrams (flowchart, sequence, class,
  state, ER, gantt) inside ```mermaid code blocks. Use this skill whenever you
  write or modify a Mermaid diagram, and especially when a Mermaid diagram fails
  to render or throws a parse error (e.g. "Parse error ... Expecting ... got
  'PS'/'STR'/'PE'"). It enforces correct label/quoting syntax so the diagram
  actually renders — critical in Obsidian, which renders Mermaid inline and shows
  the parse error in-app instead of the figure. Do NOT trigger for generic
  Markdown prose, tables, or non-Mermaid diagram formats (PlantUML, Graphviz, D2).
---

# Mermaid diagram syntax

Mermaid renders a diagram from text, and **a single malformed label aborts the whole diagram** — the renderer (Obsidian shows Mermaid inline) prints a red parse error instead of the figure. The overwhelmingly common cause is a **label that contains a special character and wasn't quoted**, so the parser misreads that character as syntax.

## The one rule that prevents most breakage

**Wrap any label whose text contains a special character in double quotes.** This applies to both kinds of label:

- **Edge labels** — `A -->|"text"| B`  (not `A -->|text| B`)
- **Node labels** — `A["text"]`  (not `A[text]`)

When in doubt, quote. Quoting is always safe; omitting quotes is only safe for plain alphanumeric / spaced text with no punctuation.

### Why unquoted parentheses are the classic failure

In a flowchart, `(` *starts a node shape* (e.g. `A(rounded)`). So an unquoted `(` inside a label makes the parser expect a node definition and fail with `got 'PS'` (PS = paren-start):

```
O -->|예 (멱등 중복)| Z        ❌  Parse error ... Expecting ..., got 'PS'
O -->|"예 (멱등 중복)"| Z      ✅  renders
```

The same holds for node labels: `X[completeBatch (5-arg)]` ❌ → `X["completeBatch (5-arg)"]` ✅.

## Common breakers and their fixes

| In a label | Why it breaks | Fix |
|---|---|---|
| `(` `)` | parsed as node-shape start | quote: `["a (b)"]`, `-->\|"a (b)"\|` |
| `<` `>` | rendered as an HTML tag | `&lt;` / `&gt;` (e.g. `count &gt; 1`), or quote |
| `"` literal quote *inside* text | ends the quoted string early | use the entity `#quot;` |
| `#` | starts a Mermaid entity code (`#35;`) | use `#35;`, or quote |
| `{` `}` `[` `]` `\|` inside text | shape / label delimiters | quote the whole label |
| a node literally named `end` (lowercase) | `end` is a reserved word | capitalize (`End`) or rename / quote |

Notes:
- Use `<br/>` for an intentional line break inside a label — it is the one HTML tag Mermaid expects.
- Quotes fix *labels*. They do **not** fix a malformed graph structure (bad arrows, undeclared subgraph, etc.) — read the error's line/column for those.

## Self-check after editing

A diagram can look fine in the source and still fail to render, so verify rather than assume. After writing or changing any ```mermaid block, scan for the most common offender — unquoted parentheses in edge labels:

```bash
grep -nE '(--?>|-\.->|==>|--[xo])\|[^"|]*[()]' <file>
```

It must return nothing. (The pattern deliberately skips already-quoted labels `|"..."|` and Markdown table rows, which legitimately use `|`.) For node labels, eyeball that any `[...]` / `{...}` containing `()`, `<>`, `"`, or `#` is wrapped in quotes.

## Editing diagrams inside a live Obsidian vault

Disk edits race with the open app and a ~60-second git auto-commit. Write the file atomically (temp file + rename) and re-read the changed region to confirm the edit landed, rather than editing in place and assuming it stuck.
