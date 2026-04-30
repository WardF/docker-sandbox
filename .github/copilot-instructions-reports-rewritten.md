## Report Generation Instructions

### General Rules

- All reports must include a TOC, hyperlinks, code blocks (where relevant), and attribution at the bottom.
- Prefer hyperlinks that navigate within the report; fall back to external files, then web resources.
- **Naming:** ALL CAPS, prefixed `AI-`, descriptive of context — e.g., `AI-PR-136-DISALLOW-NAN-INF.md`.
- **Placement:** `AI-REPORTS/` at project root unless otherwise specified. For multi-project workspaces, include the project name in the filename. Issue/PR reports go in a project-specific subdirectory under `AI-REPORTS/`. Deep-research reports go in `AI-REPORTS/RESEARCH/`.
- **Status changes:** when a report is updated and the PR/issue status has changed, prepend the new status to the filename (e.g., `MERGED-AI-PR-...`), move the file into a matching subdirectory (e.g., `MERGED/`), and update the status field in the report.
- **Draft PRs:** reports for PRs that are in draft state must be prefixed with `DRAFT-` (e.g., `DRAFT-AI-PR-...`) and placed in a `DRAFT/` subdirectory inside the project-specific reports directory (e.g., `AI-REPORTS/netcdf-c/DRAFT/`). When a draft PR is promoted to ready-for-review, remove the `DRAFT-` prefix and move the file up to the main project subdirectory. When it merges or closes, apply the normal `MERGED-` / `CLOSED-` prefix and move to the matching subdirectory.
- **CI failures:** report them; do not investigate them.
- **Reference links:** Markdown reference link definitions (`[label]: url`) MUST be present so that inline citations resolve as clickable links. References MUST be cited inline in the body — not only listed in an appendix.
- **Citation anchors and backlinks:** Every inline citation in the body must be immediately preceded by an HTML anchor: `<a id="cite-N-K"></a>[text][ref-N]`, where N is the reference number and K is the sequential use count (1 for the first use, 2 for the second, etc.). The reference in the body should be presented using standard conventions, e.g. superscript, or bracketed reference number, to visually indicate that it is a linked, numbered reference. The References appendix table must include a `↩` column with links back to each anchor: `[↩](#cite-N-1)` for a single use, `[↩1](#cite-N-1) [↩2](#cite-N-2)` for multiple uses. This is what makes references bidirectionally navigable.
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
- Number sections hierarchically: `1)`, `2)`, `2.1)`, `2.2)`, etc.
- Use bullet lists within sections for sequences of individual points.
- Match depth to complexity: simple topics need only a section or two; multi-layered problems use the full structure.

### Table of Contents

Include every heading at every level, properly indented to reflect nesting depth. All entries must use the hierarchical numbering scheme.

### Near the Top of Every Document

- **Audience line:** one sentence identifying the intended reader and assumed background knowledge.
- **Prompt summary:** A verbatim copy of the user's request, and then brief restatement of the user's request showing how it was interpreted.
- **How to read this document:** (Present this in a highlighted callout block). A brief statement of how to read the document as follows (not verbatim if it can be updated for clarity):
   - Scan the front matter for initial summary information
   - Read the Appendices for additional insights
   - Visit the body of the report based on these initial impressions.

### Style

- **Bold the first use** of each domain-specific term or identifier inline. No separate glossary unless the document is reference material.
- Use status emoji (🔴 🟡 🟢 ✅ ❌) to communicate importance and state. Limit emoji to status use — no decorative overuse.

### Narrative Order (within each section)

1. Context / background
2. Current or original state
3. Why it matters / what went wrong
4. Resolution or recommendation

Explain *why*, not just *what*.

### Code

- Always use fenced code blocks with a language tag.
- Use ` ```diff ` for before/after comparisons.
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

---

## Context-Specific Rules

Context-specific rules take precedence over the general rules above when they conflict.

### Code Reports

Avoid pseudo-code. Clearly mark any pseudo-code that cannot be avoided.

### Issue Reviews (in order)

#### Required Sections (in order)

1. **Metadata table** (compact Markdown): Issue link, author, participants.
2. **Verdict blockquote** — immediately after the metadata table, before the TOC. Describes whether the issue is valid, and an estimate of how urgent (or not) the issue is.  
   > **Verdict: [Verdict Decision] ** Brief reason.
3. **Background** section:
   - One subsection per linked GitHub issue: summarize the issue and any discussion on it.
   - One subsection summarizing any linked PR discussion (review comments, conversation).

### PR Reviews

#### Required Sections (in order)

1. **Metadata table** (compact Markdown): PR link, author, requested reviewer, status, branch, net change count.
2. **Verdict blockquote** — immediately after the metadata table, before the TOC. The verdict should help guide whether the PR should be accepted as is, with changes, or rejected. 
   > **Verdict: [Verdict Decision] ** Brief reason.
3. **Background** section:
   - One subsection per linked GitHub issue: summarize the issue and any discussion on it.
   - One subsection summarizing the PR discussion (review comments, conversation).
4. **File-by-File Analysis** — one `###` section per changed file:
   - `####` sub-sections per changed function or logical block (narrative only — do not mix issues into the narrative).
   - `#### Issues` at the end of each file section. Rename to `#### No Issues` if none exist.
     - `##### Issue N — Short title (Severity)` per issue.
5. **Issues and Recommendations Summary** table, sorted High → Medium → Low.
6. **AI-Authorship Assessment:** evaluate whether the PR appears AI-generated; estimate the extent of human review.
7. **CI / Platform Compatibility:** acknowledge every platform in the CI matrix. Note only real concerns — do not manufacture issues where none exist.
8. **Summary** (numbered points).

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

**References** (always the final appendix): enumerate all sources used. Format as a 3-column table: `# | ↩ | Reference`. The `↩` column must contain `[↩](#cite-N-K)` backlinks to the HTML anchors placed in the body (see Citation anchors and backlinks above). Inline citations must clearly map to this list. Markdown reference link definitions (`[ref-N]: url`) must be included so forward citations are also clickable.

### PR Reviews Only

**Extractive Contribution Score** — 3-column table: `Dimension` | `Assessment` | `Score` (🟢 / 🟡 / 🔴). Score range 1 (not extractive) to 10 (extremely extractive). Base the score on:
- Stated impact of the PR
- Actual findings of the review
- Maintainer effort to independently verify the PR's claims — including effort to evaluate any suggested fixes

**Potential Unintended Consequences** — one subsection per consequence. If none are identified, state that explicitly. Only include consequences of real significance.
