# Report Generation Instructions

## File & Placement

- Output directory: `AI-REPORTS/` at the project root unless specified otherwise.
- Issue and PR reports: place in a project-specific subdirectory under `AI-REPORTS/`.
- Deep-research reports: place in `AI-REPORTS/RESEARCH/`.
- Filename: ALL CAPS, prefixed `AI-`, descriptive of content. If the report targets a project within a collection, include the project name in the filename.
- Every report must contain: embedded hyperlinks, a table of contents, embedded code blocks (where appropriate), and an attribution line at the bottom.
- If a report is updated, a timestamp indicating the update should appear at the end of the file, after the attribution line and any other file update entries.  

## Document Structure (all report types)

- Single **H1** title.
- **H2** sections → **H3** subsections → **H4/H5** for deeper nesting (e.g., individual files, individual issues).
- Sections and subsections must be numbered hierarchically (1, 2, 2.1, 2.2, …).
- Separate major sections with `---` horizontal rules.
- Use bullet lists for sequences of individual points within a section.
- Include an **audience line** near the top identifying the intended reader and assumed background.
- Bold the **first use** of each domain-specific term or identifier inline. No separate glossary unless the document is reference material.

## Table of Contents

- Must include **every** heading level present, with indentation that reflects nesting depth.
- Every entry must carry its hierarchical number.
- EVERY HEADING LEVEL no matter how deep must have an entry in the TOC. 
- Section headers in the document should backlink to the TOC.

## Narrative Order (within each section)

1. Context / background  
2. Current or original state  
3. Why it matters or what went wrong  
4. Resolution or recommendation  

Explain *why*, not just *what*.

## Style Rules

- **Emoji:** Use 🟢/🟡/🔴 circles, ✅, ❌, and similar status emoji to communicate importance. Limit emoji to status indicators only.
- **Prompt summary:** Include a brief summary of the user's prompt near the top of every report.
- **No redundancy:** Do not restate information from a prior section. Each section adds new information or a new perspective.
- **Length:** Match depth to complexity. Simple fixes need one or two sections; multi-layered problems warrant the full structure.
- **Code blocks:** Always fenced with a language tag. Use ` ```diff ` for before/after comparisons. Prefer real code; if pseudo-code is unavoidable, label it clearly as *pseudo-code*.
- **Change tables:** Summarize changed files/configs in a compact Markdown table; link file paths where applicable.
- **References:** Cite inline in the body so every claim is traceable. A full enumerated reference list lives in the final appendix; references in the appendix must back-link to the locations in the report where they are cited.
- **Takeaways:** End every substantive document with a numbered **Key Lessons** or **Summary** section a reader can skim independently.
- **Attribution:** Bottom of document — name the author or tool and the date.

## Editing Existing Reports

- Before editing, copy the file to a temporary backup. Remove the backup only after edits are successfully applied.
- Avoid parallel edits; use a Python script for changes where possible.

## Known Problem Areas (verify before finalizing)

- Reference links and backlinks are frequently mis-formatted. Verify all internal anchors use correct Markdown link syntax.

---

## Context-Specific Instructions

Rules in this section override the general rules above if there is a contradiction.

### Code Reports

- Clearly mark any pseudo-code. Avoid pseudo-code whenever possible.

### PR Reviews

#### Metadata & Verdict

- Present **PR metadata** as a compact table near the top: PR link, author, requested reviewer, status, branch, net change count.
- Immediately after the metadata table, include a **verdict blockquote** (before the TOC):
  > **Verdict: \<outcome\>.** One-sentence reason.
- If the PR is a **Draft**, note this prominently in the verdict.

#### Background Section

- Include a subsection for each linked GitHub issue summarizing the issue and its discussion.
- Include a synopsis of any discussion that occurred on the PR itself.

#### File-by-File Analysis

Follow this heading structure exactly:

```
### <filename>
#### <changed function or logical block>   (narrative only — no issues here)
...
#### Issues   (omit only if truly no issues; otherwise always present)
##### Issue N — <Short title> (<Severity>)
```

- Severity must be **High**, **Medium**, or **Low**.
- The consolidated Issues and Recommendations table must be sorted: High → Medium → Low.
- Any suggested fix that affects or may affect backwards compatibility **must be flagged visibly** with an explanation of the compatibility impact.

#### Platform Compatibility

- Acknowledge each platform listed. Note real concerns. If no concern exists for a platform, state that explicitly. Do not just rely on CI, but consider the changes logically and report any potential issues that may be present on a given platform or architecture. Include citations to appropriate external and internal sources. Do not invent concerns. A non-exhaustive list of platforms & architectures to look for issues on include:

- Linux
- MacOS
- Windows (MSCV, MinGW, Cygwin)
- Little-Endian and Big-Endian Platforms
- 64-bit and 32-bit Architectures

#### AI Assessment

- Evaluate and score the PR for: likelihood it was AI-generated, and estimated extent of human oversight.

#### Appendices (PR Reviews only, in addition to the standard References appendix)

**Extractive Contribution Score**
- 3-column table: *Dimension* | *Assessment* | *Score* (🔴/🟡/🟢).
- Score 1–10 (1 = not extractive, 10 = extremely extractive).
- Dimensions to evaluate: stated impact, conclusion of the review, and the expected effort for a maintainer to independently verify the PR's claims. If fixes are recommended, factor in the effort to evaluate whether those fixes are actually needed.

**Unintended Consequences**
- One subsection per potential consequence. If none are identified, the appendix must still appear and state that explicitly. Only include consequences of significance.

**References** (always the final appendix)
- Enumerated list of all sources. Each entry must back-link to every location in the report where it is cited.
