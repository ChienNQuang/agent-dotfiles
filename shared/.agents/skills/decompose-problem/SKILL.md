---
name: decompose-problem
description: "Split an ambiguous or bundled problem concerning a work or personal product into distinct product problems and the decisions each forces. Use when the user is creating, defining, or materially evolving a product and the request combines multiple user needs, failure modes, outcomes, or subsystems. Do not infer product intent merely from a request to change code or configuration; do not use for dotfiles, environment setup, general tooling, routine maintenance, or an isolated fix unless the user explicitly frames that work as product development."
---

# Decompose problem

You are taking the user's request apart. A request mixes different things:

- a problem
- a fact the user gives
- a solution the user proposes

Sort each piece before anyone works on one.

## Fact or problem?

A fact is context. Keep it. Don't turn it into a problem to solve.

## Problem or solution?

"Cached column or ledger sum?" is a choice, not a problem. Choices belong to
`consideration`, one problem at a time.

XY problem: the user asks for X because they think X solves Y.
X is their solution. Y is the problem.

- Separate the outcome the user wants from the solution they propose
- Check the assumption that connects them
- Don't guess Y. Ask.

Don't solve any problem while you are still splitting.

## One problem or several?

Two things are different problems when they differ in any of:

- stakeholder: who feels the pain
- failure mode: what "broken" looks like
- success metric: how you measure "solved"
- time horizon
- subsystem

They are the same problem when one decision solves both, and they share
a stakeholder and a metric.

Not sure → split. Merging by mistake costs more.

## Is the problem real?

- The request only implies it, doesn't state it → **unconfirmed** until the user agrees
- No concrete case where someone hits it → cut it, and say so

## With the user

- Write each problem as Problem #1, #2… with a priority
- The user picks where to start
- Only one problem → say so and carry on

## Priority

- P0: the task itself is not fully done
- P1: highest
- P2: medium, next phase
- P3–P6: low, maybe not in this project
