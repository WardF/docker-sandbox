## Report Generation Instructions

### General Rules

- All reports must include a TOC, hyperlinks, code blocks (where relevant), and attribution at the bottom.
- Prefer hyperlinks that navigate within the report; fall back to external files, then web resources.
- **Naming:** ALL CAPS, prefixed `AI-`, descriptive of context — e.g., `AI-PR-136-DISALLOW-NAN-INF.md`.
- **Placement:** `AI-REPORTS/` at project root unless otherwise specified. For multi-project workspaces, include the project name in the filename. Issue/PR reports go in a project-specific subdirectory under `AI-REPORTS/`. Deep-research reports go in `AI-REPORTS/RESEARCH/`.
- **Status changes:** when a report is updated and the PR/issue status has changed, prepend the new status to the filename (e.g., `MERGED-AI-PR-...`), move the file into a matching subdirectory (e.g., `MERGED/`), and update the status field in the report.
- **Draft PRs:** reports for PRs that are in draft state must be prefixed with `DRAFT-` (e.g., `DRAFT-AI-PR-...`) and placed in a `DRAFT/` subdirectory inside the project-specific reports directory (e.g., `AI-REPORTS/netcdf-c/DRAFT/`). When a draft PR is promoted to ready-for-review, remove the `DRAFT-` prefix and move the file up to the main project subdirectory. When it merges or closes, apply the normal `MERGED-` / `CLOSED-` prefix and move to the matching subdirectory.
- **CI failures:** report them; do not investigate them.
- **Reference links:** Inline citations must jump to the numbered References table, not to external sources. Use `[[#^references-table|3]]` for reference 3, or `[[#^references-table\|3]]` inside a table. Place `^references-table` on a separate line with a blank line before and after it, immediately following the References table. The citation number identifies the matching row; Obsidian jumps to the table, not an individual row. Put external source links only in the References table's `Reference` column.
- **Citation targets and backlinks:** Give each cited paragraph or structured block one unique Obsidian block ID, such as `^cite-3-1` for the first use of reference 3. Place it at the end of a paragraph, or on a separate line with a blank line before and after a table, callout, or other structured block. The References table's `↩` column must link back to each containing block with `[[#^cite-3-1\|↩]]`, or `[[#^cite-3-1\|↩1]] [[#^cite-3-2\|↩2]]` for multiple uses. Multiple citations in the same block share its ID. Obsidian cannot jump to a specific table cell, so the backlink lands at its containing table; don't describe that as an exact cell jump.
- **External citations for technical claims:** Assertions about language-defined or platform-defined behavior — undefined behavior, standard library semantics, POSIX behavior, compiler or OS specifics — MUST be accompanied by an external citation (e.g., C/C++ standard, POSIX specification, cppreference.com, or relevant vendor documentation). Do not assert UB or standard behavior without a citable source.

### Editing Existing Reports

- Before editing, copy the file to a `.bak` temporary. Remove it only after changes are successfully applied.
- Use a Python script for edits where possible. Avoid parallel edits.

---

## Document Style

### Structure

- Single **H1** title.
- **H2** sections, **H3** subsections; **H4**/**H5** for deeper nesting (e.g., individual files, individual issues within a file).
- Separate major sections with `---`.
- Number sections hierarchically: `1)`, `2)`, `2.1)`, `2.2)`, etc. Use readable titles with this numbering in both headings and TOC labels, for example `## 1) Prompt Summary` and `### 2.1) PR discussion`.
- Use bullet lists within sections for sequences of individual points.
- Match depth to complexity: simple topics need only a section or two; multi-layered problems use the full structure.

### Table of Contents

Include every heading at every level, properly indented to reflect nesting depth. All entries must use the hierarchical numbering scheme.

### Internal Links: Obsidian Notebooks

- **Obsidian Reading View without community plugins is the default for workspace reports.** Use native [Obsidian heading and block links](https://help.obsidian.md/links). Do not substitute GitHub/VS Code slug fragments or raw HTML anchors; those are not reliable Obsidian navigation targets. Obsidian internal links are not expected to work in generic Markdown previews.
- **Use literal heading text for every section jump**, including the TOC, callouts, cross-references, and appendix links. For `## 1) Prompt Summary`, write `[[#1) Prompt Summary]]`. To shorten the label, use `[[#1) Prompt Summary|Prompt Summary]]`; inside a table, escape the alias pipe: `[[#1) Prompt Summary\|Prompt Summary]]`. Keep headings unique and preserve their numbering and punctuation in link destinations.
- **Use native block IDs for inline citations and citation backlinks**, as described above. Use direct Markdown links for source titles in the References table.
- **Before finalizing**, verify that every section link matches its literal heading, every citation points to the References table and has a matching numbered row, every backlink resolves to the corresponding cited block, and each table's alias pipes are escaped. Check that external source links appear only in the References table. If Obsidian is available, click a numbered subsection, an inline citation, the corresponding external source link, and a backlink in Reading View without community plugins. Otherwise report only source-level verification.

### Near the Top of Every Document

- **Audience line:** one sentence identifying the intended reader and assumed background knowledge.
- **Prompt summary:** A verbatim copy of the user's request (in a blockquote), and then a brief restatement of the user's request showing how it was interpreted.
- **How to read this document:** **(Required for all reports — do not omit.)** Present this in a `> [!NOTE]` highlighted callout block. A brief statement of how to read the document as follows (not verbatim if it can be updated for clarity):
   - Scan the front matter for initial summary information
   - Read the Appendices for additional insights
   - Visit the body of the report based on these initial impressions.

### Style

- **Bold the first use** of each domain-specific term or identifier inline.
- Use status emoji (🔴 🟡 🟢 ✅ ❌) to communicate importance and state. Limit emoji to status use — no decorative overuse.

### Narrative Order (within each section)

1. Context / background
2. Current or original state
3. Why it matters / what went wrong
4. Resolution or recommendation

Explain *why*, not just *what*.

### Code

- Always use fenced code blocks with a language tag.
- Use ` ```diff ` for before/after comparisons. ALWAYS include line numbers/line number ranges when showing diff blocks or making change suggestions.
- Prefer real code over pseudo-code. Clearly label any pseudo-code that cannot be avoided.

### No Redundancy

- Do not restate information already covered in a prior section.
- End substantive documents with a numbered **Summary** or **Key Lessons** section a reader can skim independently.

### Change Tables

Summarize changed files or configs in a compact Markdown table with linked file paths where possible.

### Attribution and Caveat

At the **bottom** of every document:
1. Attribution line: name the tool/author and date.
2. Immediately after, an AI limitation `[!CAUTION]` block.

Adapt the caveat text to the specific report context (e.g., call out any known errors made during the session, or note any conflict of interest). Do not copy the template verbatim if a more specific caveat is warranted. Template:

```markdown
> [!CAUTION]
> **AI Limitation Caveat.** This report was generated by an AI tool. The findings and
> assertions it contains may be stated with apparent confidence and still be wrong.
> Errors may only surface when independently verified by a human. The model that produced
> this report can make incorrect claims, and will agree when corrected — that pattern is
> not fixed by acknowledging it here. Treat every finding as a starting point for human
> verification, not a conclusion.
```

3. Include the same AI limitation block immediately after the 'how to read' section at the top of the document, separating the two blocks with a '---' line. The AI limitation block at the top of the file should be identical to the block at the end, so you should insert this top-block after generating the bottom block.

---

## Context-Specific Rules

Context-specific rules take precedence over the general rules above when they conflict.

### Code Reports

Avoid pseudo-code. Clearly mark any pseudo-code that cannot be avoided.

### Issue Reviews (in order)

#### Required Sections (in order)

1. **Metadata table** (compact Markdown): Issue and/or PR link, author, participants.
2. **Verdict blockquote** — immediately after the metadata table, before the TOC. Describes whether the issue is valid, and an estimate of how urgent (or not) the issue is.  
   > **Verdict: [Verdict Decision] ** Brief reason.
3. **Background** section:
   - One subsection per linked GitHub issue: summarize the issue and any discussion on it.
   - One subsection summarizing any linked PR discussion (review comments, conversation).
4. **Appendix: Adversarial Assessment** — required; see Appendices below.

### PR Reviews

#### Document-Level Structure (every PR review, without exception)

The top of the document MUST contain all of the following, in this order:

1. **H1 title**
2. **Audience line** — one sentence: `**Intended audience:** …`
3. **"How to read this document" callout** — a `> [!NOTE]` block with at least: scan the verdict → check Issues/Recommendations → read Background → visit File-by-File Analysis.
4. **Metadata table** (compact Markdown): PR link, author, requested reviewer, status, branch, net change count.
5. **Verdict blockquote** — immediately after the metadata table, before the TOC.
   > **Verdict: [Verdict Decision]** Brief reason.
6. **Table of Contents** — every heading at every level, hierarchically numbered.

#### Required Body Sections (in order)

1. **Prompt Summary** — verbatim user request (in a blockquote) followed by a one-paragraph interpretation.
2. **Background** section:
   - One subsection per linked GitHub issue: summarize the issue and any discussion on it.
   - One subsection summarizing the PR discussion (review comments, conversation).
3. **File-by-File Analysis** — one `###` section per changed file:
   - `####` sub-sections per changed function or logical block (narrative only — do not mix issues into the narrative).
   - `#### Issues` at the end of each file section. Rename to `#### No Issues` if none exist.
     - `##### Issue N — Short title (Severity)` per issue.
4. **Issues and Recommendations Summary** table, sorted High → Medium → Low.
5. **AI-Authorship Assessment:** evaluate whether the PR appears AI-generated; estimate the extent of human review.
6. **CI / Platform Compatibility:** acknowledge every platform in the CI matrix. Note only real concerns — do not manufacture issues where none exist.
7. **Summary** (numbered points).

#### Required Appendices (every PR review, without exception)

- **Appendix: Extractive Contribution Score** — 3-column table (see Appendices section below). **This appendix is mandatory for all PR reviews.**
- **Appendix: Potential Unintended Consequences** — one subsection per consequence. State explicitly if none exist.
- **Appendix: Adversarial Assessment** — challenge the PR's central claim as specified under Issue and PR Reviews below. Place immediately before the Glossary.
- **Appendix: Glossary** — alphabetized `Term | Meaning` table as specified under All Reports below. Place immediately before References.
- **Appendix: References** — 3-column table as specified under All Reports below. Always the final appendix.

#### Pre-flight Checklist

Before finalising a PR review, verify every item on this list is present:

- [ ] Audience line present
- [ ] "How to read this document" `[!NOTE]` callout present, before metadata table
- [ ] Metadata table present with all required fields
- [ ] Verdict blockquote immediately after metadata, before TOC
- [ ] TOC covers every heading at every level
- [ ] Obsidian section wikilinks match literal headings, and citation backlinks match their intended native block IDs
- [ ] §1 Prompt Summary includes verbatim request in a blockquote
- [ ] Background has one subsection per linked issue
- [ ] Every file-by-file section ends with `#### Issues` or `#### No Issues`
- [ ] Issues table sorted High → Medium → Low with explicit severity labels
- [ ] AI-Authorship Assessment present
- [ ] CI/Platform Compatibility covers every platform in the CI matrix
- [ ] Summary present as numbered points
- [ ] **Extractive Contribution Score appendix present** (3-column table, score 1–10)
- [ ] **Potential Unintended Consequences appendix present**
- [ ] **Adversarial Assessment appendix present**, listed in the TOC and immediately preceding the Glossary
- [ ] Glossary appendix appears in the TOC and immediately precedes References
- [ ] Every inline citation jumps to the References table, displays its source number, and belongs to an Obsidian block with a backlink
- [ ] References appendix is a 3-column `# | ↩ | Reference` table with backlinks
- [ ] External source links appear only on the corresponding titles in the References table
- [ ] Attribution line and `[!CAUTION]` caveat at the bottom

#### Issue Severity

Use exactly: **High**, **Medium**, or **Low**.

#### Backwards Compatibility

Do not suggest fixes that affect backwards compatibility without a highly visible warning that explains the impact.  Backwards compatibility breakage must be avoided at all cost.

#### Platform compatibility

For PRs, you must consider whether changes would break on the following common platforms:
* 32-bit systems
* 64-bit systems
* AMD architecture
* ARM architecture
* Big-Endian Architecture
* Little-Endian Architecture

You must also consider whether changes would break platform compatibility for Windows (MSVC as well as Cygwin or MinGW environments), Linux, or MacOS systems. 

#### Draft PRs

Note Draft status explicitly in the verdict.

---

## Appendices

### All Reports

**Glossary** (required for every report): Include a numbered H2 appendix labeled `Appendix: Glossary` immediately before the References appendix, and list it in the TOC. Use an alphabetized `Term | Meaning` table. Define report-specific terms, acronyms, and identifiers that the intended audience may not know. Expand acronyms and explain what each term means in this report in one or two sentences. If no terms need defining, keep the appendix and write "No glossary entries are needed for the intended audience."

**References** (always the final appendix): enumerate all sources used. Format as a 3-column table: `# | ↩ | Reference`. Assign the table the `^references-table` block ID. The `#` column matches the numbers displayed by inline citations; the `↩` column contains native block backlinks such as `[[#^cite-3-1\|↩]]` to the cited passages or tables. The `Reference` column links each descriptive source title directly to its external source.

### Issue and PR Reviews

**Adversarial Assessment** (required for every issue and PR review): Include a numbered H2 appendix labeled `Appendix: Adversarial Assessment`. List it in the TOC and place it immediately before the Glossary.

Start from the working hypothesis **"This is incorrect."** Treat it as a hypothesis to test, not a conclusion to defend. For an **issue**, challenge whether the reported behavior is a defect, whether the proposed cause explains the evidence, and whether the claimed impact or urgency is justified. For a **PR**, challenge whether the change addresses the underlying problem, whether its tests distinguish the fix from the old behavior, and whether it preserves any guarantees it claims to preserve.

Present the strongest evidence-backed objection, the strongest evidence against that objection, and what would resolve any remaining uncertainty. Cite the evidence inline using the report's existing citation and backlink conventions. Distinguish confirmed findings from unverified concerns; if no material objection survives, say so and explain why. If an objection changes the verdict or recommendation, update the main review rather than leaving the finding buried in the appendix.

### PR Reviews Only

These two additional appendices are **mandatory** for every PR review. A PR review is incomplete without them.

**Extractive Contribution Score** — 3-column table: `Dimension` | `Assessment` | `Score` (🟢 / 🟡 / 🔴). Score range 1 (not extractive) to 10 (extremely extractive). Base the score on:
- Stated impact of the PR
- Actual findings of the review
- Maintainer effort to independently verify the PR's claims — including effort to evaluate any suggested fixes

**Potential Unintended Consequences** — one subsection per consequence. If none are identified, state that explicitly with a brief explanation of why. Only include consequences of real significance.
