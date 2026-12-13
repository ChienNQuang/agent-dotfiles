---
name: technical-design
description: "Write a technical design doc for a work or personal product. Use when the user asks for a technical design, or a product change still needs decisions about how to build it. Do not use for dotfiles, environment setup, general tooling, routine maintenance, or an isolated fix."
---

# Technical design

A technical design doc says how the system will be built. Write it as an outline
(see `writing-style`). Fill a section only with what the user said or what you found.
Ask about the rest.

## The doc

```markdown
# TLDR
# Background
# Goals
# Requirements
# Components (optional)
# Design
# Considerations
```

- **TLDR**: the design in a few bullets
- **Background**: how the system works today, before this change
- **Goals**: what this change must achieve
- **Requirements**: one small bullet per requirement. One bullet = one thing someone
  can check. Group by who it is for.

  ```markdown
  - Tenant Admins
    - Can give a user a credit amount for a billing cycle
    - Know every user's usage total
  - Users
    - Know their own usage total
  - System
    - Block a request when usage > effective limit
  ```

- **Components** (optional, any name works): the parts this system may have,
  one line each: `Name: what it is`
- **Design**: the decisions already made. Nothing undecided goes here.
  Split by the high-level parts of this design, for example `## DB design`,
  `## User flow`, `## Features`.
- **Considerations**: what is not decided yet. See below.

## Considerations

- Where they come from: split the sections above into smaller questions,
  or raise a big question that needs an answer
- Each one stands on its own. Use the split test in `decompose-problem`.
- Give each a priority: `P0: Usage attribution`
- Work each one with `consideration`
- Not decided yet → leave it listed. Don't force a decision.
- Decided → write the result in Design
- Research (competitors, other systems) lives inside the consideration that needs it.
  First agree with the user on what you are looking for. Then research.

## Not everything needs the consideration format

Use the lightest note that holds the thinking:

- Problem → example → how bad → ideas
- A plain list: `To be decided`, `Need to revise`, `Questions`

Use the full `consideration` format when there are real options to compare.
