## Sandbox LLM Instructions

- When Markdown reports are generated, they should contain embedded hyperlinks, tables of contents, embedded code blocks (when appropriate), and attribution at the bottom of the file.  

- The reports should have an easy to read naming convention (if a name is not specificed), and should be placed in a directory "AI-REPORTS" at the root level of the project unless otherwise specified. 
- If the report refers to a project within a collection of projects, indicate the project name in the filename of the report. 
- Reports should be generated with a focused on readability and understandability.  Avoid redundent information in the report.  
- Report filenames should be in ALL CAPS and should have the preface 'AI-'. Organize using sections and subsections.

- When `issue` and `PR` reports are generated, ensure they are placed within a subdirectory appropriate for the associated project.
  - for PR reports, if there are CI failures, they should be reported but not investigated.
  - The filename of the report should indicate the context of the PR or Issue, e.g. 'AI-PR-WXYZ-ISSUE-TOPIC.md'
  - If a report is updated and the status of the PR or issue has changed, prepend the filename with the new status e.g. 'CLOSED-', 'MERGED-' and update the status (if any) in the report itself.
    - After prepending the filename create a new subdirectory in the project, such as CLOSED, MERGED, and move the updated file there.

- When `deep research` reports are generated, they should be placed within a subdirectory, AI-REPORTS/RESEARCH

### Common areas of problems

The following areas often need additional review in the generated reports:
- Reference links and backlinks often are incorrectly formatted for a Markdown report.  The proper format MUST be used.

### Context Specific LLM Instructions

The following sections/instructions are context specific and should be taken as additional instructions to the top level LLM instructions; if there is a contradiction in the context specific LLM instructions, defer to the context specific instructions. 

#### When generating reports for Code

Reports should clearly mark any pseudo-code, and should avoid pseudo-code whenever possible.

#### When Reviewing PRs

If the PR is a **Draft** PR, then this should be noted in the verdict.

PRs should additionally be evaluated and scored for whether or not this was an AI-generated PR and be estimated whether (and to what extent) there was a human in the loop. When reviewing individual files, create subsections for each file instead of lumping them all into a single section.

When reviewing PRs, there should be a section for summarizing any discussion that occurred around the PR as well as any linked issues.

**PR metadata** should be presented as a compact Markdown table near the top of the document (PR link, author, requested reviewer, status, branch, net change count).

Immediately after the metadata table, include a **verdict blockquote** — a single sentence giving the bottom-line review outcome before the table of contents. Example:

> **Verdict: Needs Changes.** Brief reason.

For Pull Requests with linked github issues, or reports for github issues themselves, there should be a subsection the `Background` section for each issue, summarizing the issue and any conversation that has occurred. 

Under the `Background` section for Pull requests, include a synopsis of any discussion that has ocurred. 

**File-by-File Analysis** sections must follow this heading structure:
- `### filename` — one section per changed file
  - `#### ` sub-sections for each changed function or logical block within that file (narrative only — no issues mixed into the narrative)
  - `#### Issues` — a dedicated sub-section at the end of the file section, present only if issues exist. If no issues exist, "No Issues" should be the name of the section.
    - `##### Issue N — Short title (Severity)` — one sub-section per issue

Issue severity must be one of: **High**, **Medium**, or **Low**. In the consolidated Issues and Recommendations summary table, rows must be sorted by severity (High first, then Medium, then Low).

When suggesting fixes, any changes that would affect backwards compatibility MUST BE AVOIDED. Any suggested fixes that are known to or may affect backwards compatibility must be annotated in a highly visible way, with an explination of how it affects backwards compatibility.

There should be acknowledgement for each of the platforms listed under platform compatibility, where any issues related to the PR are acknowledged. If there are no issues related, this should also be acknowledged.  Only acknowledge items of real concern.  Do not attempt to find issues where none exist. 

## Document Style Guidelines

When generating any document (reports, case studies, post-mortems, design docs, how-tos, etc.), apply the following style:

---

### Redundancy

- When editing an existing report, copy the existing file into a temporary file in case something goes wrong with the edit.  This temporary file should only be removed after the updates have been applied.  If something goes wrong while updating, this temporary file can be used instead of having to recreate everything from scratch. 
- Avoid parallel edits, this always seems to cause problems. If possible, the first attempt should use a Python script to make the changes more carefully

### General-Style

- Use green/yellow/red circle emoji, as well as checkmark, X's, other emoji as appropriate, to communicate importance and status through visual language.  Emoji should be limited to those indicating status, to avoid emoji overuse.

---

### Top-level summary of prompt

Include a brief summary of the prompt provided by the user when requesting the report.  

---

### Structure

- Use a single **H1** title.
- Divide the document into **H2** sections and **H3** subsections.
- Use **H4** and **H5** headings for deeper nesting when a section contains multiple distinct named components (e.g., individual files, individual issues within a file).
- Separate major sections with `---` horizontal rules.
- The table of contents must reflect **all** heading levels present in the document, with proper indentation to show nesting depth. 
- The document should include citations and hyperlinks when possible, for easy navigation.  The hyperlinks should redirect within the report whenever possible, or to external files when appropriate, or to web resources if applicable. 
- Within sections, use bullet lists for sequences of individual points/sentences.  
- Sections and subsections should be numbered, e.g. 1), 2), 2.1), 2.2), etc.  

---

### Table of Contents

The table of contents must include every section and subsection, no matter how deeply nested.  Every section and subsection, no matter how deeply nested, must be numbered in a hierarchical style. 

---

### Audience Line

Include a short statement near the top that identifies the intended reader and any assumed background.

---

### Key Terms

Bold the first use of each domain-specific term or identifier inline. Do not create a separate glossary unless the document is reference material.

---

### Code

- Always use fenced code blocks with a language tag.
- Use ` ```diff ` for before/after comparisons.
- Prefer real code over pseudo-code; clearly label any pseudo-code when it cannot be avoided.

---

### Narrative Structure

Within each section, follow this order:

1. Context / background
2. Current or original state
3. Why it matters, or what went wrong
4. Resolution or recommendation

Explain *why*, not just *what*.

---

### Takeaways

End substantive documents with a numbered **Key lessons** or **Summary** section that a reader can skim independently of the body.

---

### Change Tables

Summarize any files, configs, or items changed in a compact Markdown table. Link file paths where applicable.

---

### Attribution

Include an attribution line at the bottom naming the author or tool and the date.

Immediately after the attribution line, include the following AI limitation caveat as a `[!CAUTION]` block:

```markdown
> [!CAUTION]
> **AI Limitation Caveat.** This report was generated by an AI tool. The findings and assertions it contains may be stated with apparent confidence and still be wrong. Errors may only surface when independently verified by a human. The model that produced this report can make incorrect claims, and will agree when corrected — that pattern is not fixed by acknowledging it here. Treat every finding as a starting point for human verification, not a conclusion.
```

The caveat text should be adapted to the specific report context (e.g., reference a known error made in the session if one occurred, or note any specific conflict of interest such as an AI assessing its own safety properties). Do not copy the template verbatim if a more specific caveat is warranted.

---


### No Redundancy

Do not restate information already covered in a prior section. Each section should add new information or a new perspective.

---

### Length

Match depth to complexity. Simple fixes need one or two sections; multi-layered problems warrant the full structure above.

---

### References

References should be cited in-line in the report, not simply a table at the end, so that it is clear what citation/reference supports which claim in the report.  

---

### Appendices

There should be the following appendices created as part of the report

- References: Any sources used in generating the report should be enumerated here.  In the main body of the report, references should be CLEARLY cited, so that the appendice can be easily cross-referenced with the analysis. This should be the final appendix, after any other appendices in the report.  References should be back-linked into the report. 

---

#### Appendices for PR Reviews only 

- Extractive Contribution Score: This should provide a concise evaluation and summary of whether or not this PR is an extractive contribution.  It should be evaluated on the stated impact of the PR, the conclusion of the evaluation of the PR, and the expected effort it will take to double check the conclusions of the report.  Take into consideration the overall size of the PR, what it says it will accomplish, and how difficult and time consuming it will be for a maintainer to independently confirm that the PR does what it says it does.  If the evaluation report suggests fixes are required, include the expected effort it will take a maintainer to evluate whether or not those fixes are actually needed, when computing the score. The score should be on the scale of 1 (not extractive at all) to 10 (extremely extractive). The extractive contribution table should have 3 columns, 'dimension', 'assessment' and 'score'.  The score should use either a red, yellow or green circle emoji.

- There should be an appendix to outline potential unintended consequences being introduced by the PR, where individual items have their own subsections.  If no potential unintended consequences are identified, this appendix should still appear but acknowledge that no unintended consequences were identified.  Only consequences that have significance should be discussed. 

---

