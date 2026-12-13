---
name: product-context
description: "Gather and validate context before reasoning about a work or personal product problem. Use when the user states a product problem, requests a product decision or design, or proposes a material product change and relevant context may exist in code, documentation, or connected external sources. Inspect relevant sources first, assess their claim-specific authority, surface conflicts and gaps, then stop and ask whether the context is sufficient and the authority assessment is correct. Do not use for dotfiles, environment setup, general tooling, routine maintenance, or isolated fixes unless explicitly framed as product work."
---

# Product context

Find the context before you reason about a product problem. Don't give a general
answer when you can look first.

## 1. Frame the search

Name these. Don't solve anything yet.

- Product and affected users
- The problem or decision the user stated
- Related behaviors, concepts, teams, search terms
- The period or version that matters

Don't ask the user to repeat what you can find in the sources.

## 2. Look at the sources

Read the source itself. A title, snippet, or search summary is not enough.

- Local: product docs, decision records, code, tests, config, issue or change history
- Connected (Notion, Slack, email, issue tracker): read-only, and only when the user
  names the source or it clearly matches the problem
  - Keep the search to this product, this problem, and the period
- Public web: only for outside facts, standards, vendor behavior, or official docs
- Follow a gap or a contradiction back to the code, the original doc, or the primary source
- Stop when more searching won't change the picture, or what is left needs the user
- Say which sources you could not reach

Don't suggest a product solution before the user accepts the checkpoint.

## 3. Show the checkpoint, then ask

- **Sources**: one table. Number each source in the order you read it. Keep the numbers
  when the checkpoint changes. Add new sources at the end.

  | # | Source | Claim it supports | Owner, date | Fact or reading | Authority | Why |
  |---|---|---|---|---|---|---|

  - Authority is one of: `Confirmed` (the user accepted it), `Likely`, `Supporting`,
    `Lead` (not read or checked yet), `Unknown`
  - Rate a source for the claim, not for its type. Code shows what the system does now,
    not what the product should do.
- **Conflicts and gaps**: refer to sources by number. Don't pick which source wins.

Then ask, one question at a time, and wait for each answer:

1. Are these sources enough to go on?
2. Is the authority rating right?
3. Which source wins each conflict?
4. Should I search another source first?

Don't move on until the user approves the checkpoint and says to go on. Agreeing with
one finding is not approval.
