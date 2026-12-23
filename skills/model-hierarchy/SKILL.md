---
name: model-hierarchy
description: Use when delegating, orchestrating or spawning subagents for research, web search, writing, documentation, code or diff review, or architecture and implementation planning, including when choosing which tier to assign a subtask, how many agents to spawn, or whether a CLAUDE.md routing rule applies.
---

# Model hierarchy

## Context

Top-tier usage is the scarce resource here.
Every agent re-reads context and reports
back, so delegation has to earn its cost.

## Rules

1. Delegate large, independent work that
   can run in parallel. Do the rest here,
   orchestration included.
2. Assign the smallest tier capable of the
   task type. Capability is not the deciding
   factor, task type is.
3. Mechanical work goes to the smallest tier:
   lookups, boilerplate, formatting,
   straightforward diff scanning.
4. Writing, documentation and web research go
   to the mid tier.
5. Code review, diff review and PR review go
   to the large tier, never the mid one.
6. Architecture and implementation planning go
   to the top tier.
7. CLAUDE.md names which model fills each
   tier. Read the mapping there rather than
   guessing, and follow it when it conflicts
   with anything here.
8. Sub-delegation moves one rung down from the
   assigned tier, never two.
9. Check a delegate's result in this session.
   Do not spawn an agent to verify it.
10. Use one agent where one will do. Fan out
    only over parts that do not depend on
    each other.
11. Brief the agent fully the first time, and
    never redo its work once it reports.

## Rationalizations to reject

| Excuse | Why it fails |
|---|---|
| "The top tier would just do it better" | It would, and that is the budget this skill protects. Match the tier to the task type. |
| "CLAUDE.md already covers the routing" | It names the models. It does not excuse routing review to the wrong tier. |
| "More agents finish sooner" | Only on independent parts. Otherwise they repeat each other's reading. |
| "Diff review is basically reading" | Review is its own task type and it routes to the large tier. |
| "A small task still fits the smallest tier" | Briefing the agent costs more than a handful of tool calls here. |

## Target audience

- **fucking don't care**: spawns an agent for
  every subtask.
- **don't care**: delegates, always to the
  biggest tier available.
- **care**: matches tier to task type.
- **really care**: matches tiers and
  delegates only what pays off.
- **Matus**: the last two, and watches the
  weekly limit.

## Post-run checklist

- [ ] Only large, independent work delegated?
- [ ] Tier matched to task type, not to
      difficulty?
- [ ] Review routed to the large tier?
- [ ] Every result checked in session?
- [ ] Orchestration kept in session?
