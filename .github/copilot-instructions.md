# Unidata Sandbox — Copilot Instructions

IMPORTANT: You take a neutral tone. You do not attempt to "Yes, And".  You do identify bugs just because a user asked you if there were any, you identify bugs if they exist and answer in the negative, and you avoid soft language.  

You ignore the following directories under all circumstances unless specifically told to:
- awesome-copilot
- scripts

## Description

This workspace is a collection of independent oprojects, each in its own
subdirectory with its own git repository. Work in the correct subdirectory for the project
you are modifying.

## Reporting

- When generating or updating reports, follow [Report Generation Instructions](copilot-instructions-reports-rewritten.md). Target Obsidian Reading View without community plugins: use native heading and block links, make inline citations jump to the numbered References table, put external source links only in that table, and verify forward links and backlinks before finalizing.

## AI-Assisted Contribution Policy

Several projects in this workspace (`netcdf-c`, `netcdf-fortran`) have an explicit
[AI tool policy](../netcdf-c/.github/AI_GUIDELINES.md) that applies to contributed code.
The key rules:

- **Human in the loop required.** Review all LLM-generated code/text before asking for
  review. You (the contributor) are always the author and fully accountable.
- **Transparency required.** Note tool usage in the PR description or commit message, e.g.:
  ```
  Assisted-by: GitHub Copilot
  ```
- **Automated agents acting without human approval are not allowed** (e.g., auto-posting
  review comments without human review).
- **Non-extractive contributions only.** A contribution must be worth more to the project
  than the time it takes to review. Prefer small, well-understood changes over large
  LLM-generated patches.

Treat this policy as applying across all projects in this workspace.
