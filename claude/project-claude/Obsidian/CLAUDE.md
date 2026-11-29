# Obsidian Authoring Guide

Portable, cross-cutting rules for writing and editing Obsidian (Markdown) notes in any vault — the main Obsidian guide. Vault- or project-specific specifics (PARA folders, frontmatter shapes, plugins, templates, files-to-leave-alone) live in separate per-project configs that are imported/loaded alongside this file; keep only conventions that travel across every vault here.

## Documents & diagrams
- Write all documents in **Markdown**.
- Prefer **Mermaid** for diagrams (flow, sequence, relationship, graph). Use PlantUML only to extend an existing PlantUML block, or when explicitly asked.
- **Reuse a source's own figures/tables when summarizing it**: when summarizing or drawing on a PDF (or similar source) that already contains a figure, diagram, or table that carries the point, reuse the original asset (embed the capture, transcribe the table) instead of recreating it as a new graph or table. Build your own only when the original is insufficient — and then it must convey the content or meaning *better* than the original, not merely restate it. (This qualifies the Mermaid preference above and the global Mermaid rule: don't redraw what the source already shows well.)

## Links
- **Obsidian internal links**: when an Obsidian note references another Obsidian note, use an internal link (`[[wiki-link]]`), not plain text or a Markdown link.
    - **Minimal scope**: link the narrowest relevant target — a specific heading (`[[note#heading]]`) or block (`[[note#^block-id]]`) when only that part is relevant; the whole note only when the whole note is.
    - **Contextual alias**: set the display text (`[[target|alias]]`) to the word or phrase that reads most naturally in the surrounding sentence, not the raw note title.
- **Link instead of duplicating**: when authoring or refactoring a note, if existing notes already cover the content and linking is appropriate, reference them with an internal link rather than restating the content (DRY across the vault).

## Obsidian rendering gotchas
- **Mermaid numbered-list labels (Obsidian + Mermaid 11)**: in a `flowchart`/`graph`, a node label that starts with `number + period + space` renders as `Unsupported markdown: list`. Escape only the period as `\.`:
    - Wrong: `A["1. Step"]`
    - Right: `A["1\. Step"]`
    - Match only labels starting with `\d+\.\s+`, including immediately after a `<br/>`. Escape **just** the period — leave the rest of the label untouched.
    - Do **not** use the `&#46;` entity as a substitute — it is unreliable inside multiline labels.
    - Scope: `flowchart`/`graph` labels only. Do **not** apply it to regular Markdown lists, YAML arrays, `sequenceDiagram`, or `classDiagram` cardinalities.
    - Process: report the affected locations and get approval before editing, and verify the rendered output before claiming success.
- **Inline code that begins with = triggers Dataview**: a single-backtick code span whose content begins with the equals sign = (e.g. a highlight marker like \=\=text\=\=) is read by Dataview as an inline DQL query (its default DQL prefix is =) and renders a query error. To show such literal text, escape the markers (`\=\=text\=\=`) or use a fenced code block; never begin an inline code span with =.

## Search
- **Search Obsidian notes via the qmd MCP**: when you need to *search* Obsidian/Markdown notes (find a note by topic, locate where something is discussed), prefer the `qmd` MCP (`mcp__plugin_qmd_qmd__*`) — a local search engine over the vault — over `grep`/`find`. Fall back to text search only for what qmd doesn't cover: exact-string/regex matches, or non-Markdown files.
    - `query` — search with sub-queries: `lex` (BM25 keyword, exact terms), `vec` (semantic), `hyde` (hypothetical-doc); combine `lex`+`vec` for best recall, and always pass `intent`. Scope with `collection` (area | inbox | project | resource | archive).
    - `get` (single doc by path or `#docid`; supports `file.md:line` offset) / `multi_get` (glob or comma-list) to retrieve; `status` for collection descriptions and per-collection counts.
    - Only available when the Obsidian vault session exposes this MCP — if it isn't present, this rule doesn't apply; use ordinary search.
