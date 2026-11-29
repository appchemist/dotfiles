---
name: summarizer
description: Summarizes content of any form into a structured Markdown document and saves it to a file. Applies to URLs, directly pasted text, and content retrievable via MCP. Use this skill whenever the user asks to "summarize", "recap", "digest", "analyze a link", or wants content condensed — for blogs, news, GitHub READMEs, papers, docs, pasted text, and more.
---

# Summarizer

Identify the type of input, retrieve content using the most appropriate strategy, and produce a structured Markdown summary. Display the result in the conversation and save it to a file.

## Content Acquisition Strategies

When input arrives, first determine its type, then pick the right strategy.

### Strategy 1: MCP First (URL with a dedicated MCP tool available)

If a platform-specific MCP tool is available, prefer it over WebFetch — MCP typically returns richer, more accurate content.

Example situations:
- YouTube video URL → fetch subtitles/metadata via YouTube MCP
- Notion page URL → fetch original content via Notion MCP
- GitHub issue/PR URL → fetch details via GitHub MCP
- Any other service with a dedicated MCP tool

Fall back to WebFetch if MCP fails.

### Strategy 2: WebFetch (URL with no dedicated MCP)

For general web pages, blogs, news articles, documentation sites, and similar, fetch content with WebFetch.

### Strategy 3: Direct Summarization (text provided inline)

When the user pastes text directly or shares content in the conversation, skip fetching and summarize the provided text immediately. Use whatever source information the user provides for attribution.

## Workflow

1. Identify the input type and select a strategy from the above
2. Retrieve content using that strategy (skip this step if text is provided directly)
3. Understand the content and write a Markdown document following the format below
4. Output the Markdown in the conversation
5. Save to a file and tell the user the full path

## Language

- Write in whatever language the user specifies
- Default to English if no language is specified

Examples:
- "Summarize this in Korean" → Korean
- "要約して" → Japanese
- No specification → English

## Output Format

Always use exactly this structure:

```markdown
# [Title]

> **Source**: [URL, "inline text", or source description]
> **Summarized**: [YYYY-MM-DD]
> **Language**: [language name]

## TL;DR

[1–3 sentences. Compress the core idea so a reader who only reads this section walks away informed.]

## Key Points

- [Key point 1]
- [Key point 2]
- [Key point 3]
- ...

## Insights & Takeaways

- [Actionable idea or practical application from this content]
- [Notable angle or implication worth highlighting]
```

"TL;DR" must be an original synthesis written after understanding the whole — not a copy of the opening sentence.

"Insights & Takeaways" should surface real value or actionable ideas, not just restate facts.

## File Saving

- Save to the path the user specifies, or the current working directory if none is given
- Filename format: `YYYY-MM-DD_[title-slug].md`
  - Example: `2024-01-15_getting-started-with-rust.md`
  - Slug: lowercase letters, numbers, and hyphens derived from the title
- Tell the user the full saved path after writing

## Error Handling

- **MCP failure**: Fall back to WebFetch; if that also fails, explain why
- **Fetch failure**: Explain the reason immediately and suggest alternatives (cache, archive, etc.)
- **Very long documents**: Map the whole document first (headings, intro, conclusion), then read the sections that carry its main claims in full; skim the rest. If coverage is incomplete, say which parts you reviewed and which you skipped instead of claiming full coverage
- **Login-required pages**: Inform the user of the access barrier and suggest a dedicated MCP or public cache
