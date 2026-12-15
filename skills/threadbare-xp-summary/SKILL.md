---
name: threadbare-xp-summary
description: Audit which endlessm/threadbare GitHub issues still need an XP Summary, keep xp-summary-missing.csv in sync, and write or score XP Summaries with the Threadbare XP calculator rubric (Minimal 50, Moderate 75, Extensive 150).
---

# Threadbare XP Summaries

Use this for anything about XP Summaries on endlessm/threadbare issues:
auditing which issues lack one, syncing the working list, or scoring an
issue.

## Which issues need one

An open issue needs an XP Summary unless any of these hold:

- It already has one (see detection below).
- It has an assignee. Someone is already on it.
- It has the `good first issue` label. Those are tracked separately.
- Its title starts with `Side Quest`. That is a separate side project.
- It is an epic, meaning the work lives in its sub-issues. Detect it with
  the sub-issues API, not a hardcoded list. Any count above zero is an
  epic:

      gh api repos/endlessm/threadbare/issues/<n>/sub_issues --jq 'length'

## Detecting an existing XP Summary

It appears in several formats:

- A collapsed block: `<details>` with
  `<summary>XP Summary (total 275)</summary>` and the table inside. This is
  the current calculator output.
- A heading, `### XP Summary (total 225)`, then the table. Older issues.
- Occasionally a bold line instead of a heading.

Require both the phrase and the table, so issues that only talk about
adding one are not counted, and match the phrase anywhere so the details
format is found:

```python
re.search(r'(?i)xp\s*summary', body) and re.search(r'(?im)^\s*\|\s*Subdomain\s*\|', body)
```

## The working list

The list lives in `xp-summary-missing.csv` at the Threadbare repo root,
with columns `number,title,labels,url,body_empty,notes`. It is untracked,
so keep it out of commits.

When syncing it:

- Only remove rows, and refresh `title`, `labels` and `body_empty` in
  place.
- Preserve the `notes` column.
- Report newly qualifying issues instead of adding them. I prune the file
  by hand, so rebuilding it from scratch would bring back rows I dropped
  on purpose.

## Scoring with the XP calculator

The calculator is at
https://docs.google.com/spreadsheets/d/1qBJhlfMzdVd638RGXJ-VFCA0dQB8nkMfnsEzMo5XP6U/edit?gid=169840724

It is readable without auth. Read it through the CSV export:
`https://docs.google.com/spreadsheets/d/<id>/export?format=csv&gid=<gid>`.

- `gid=169840724` is the calculator.
- `gid=461725219` is the rubric.
- `gid=0` is an older example on a different scale. Do not score from it.

Each subdomain is scored on three skills: Problem Solving, Creativity &
Design Thinking, and Technical Literacy. Each skill has three tiers on
one shared scale: Minimal 50, Moderate 75, Extensive 150. Those are the
only values. Some old issues contain 100, which the calculator cannot
produce, so never copy that.

Tier wording that decides borderline cases:

- Problem Solving. Minimal: limited scope with clear direction. Moderate:
  multi-step, may need research, planning or iteration. Extensive:
  open-ended, needs original work or novel solutions.
- Creativity & Design Thinking. Minimal: idea generation within
  constraints or a defined framework. Moderate: may need iteration and
  independent design decisions. Extensive: needs initiation and oversight
  of unique artifact creation and refinement.
- Technical Literacy. Minimal: foundational tool knowledge. Moderate "may
  require programming". Extensive "requires programming" or
  professional-level tool knowledge. The may/requires distinction decides
  it when a task cannot be done without code.

An issue can be scored under up to three subdomains. Subdomain names
match the repo's issue labels, prefixed by domain, for example
`Art: Aesthetics & Visual Design`,
`Engineering: Gameplay & Systems Programming`,
`Game Design: Game Feel & UX`.

## Writing a new XP Summary

Use the collapsed format the calculator outputs (its "XP data for GitHub"
cell). Keep the blank line after the summary line, or the table will not
render. Trailing spaces in subdomain names are safe to trim.

```
<details>
<summary>XP Summary (total 150)</summary>

| Subdomain | Skill | XP |
| - | - | - |
| Engineering: Gameplay & Systems Programming | Problem Solving | 150 |
</details>
```

The calculator used to output a `### XP Summary (total N)` heading, so
re-read that cell rather than assuming the format.
