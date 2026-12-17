---
name: agent-team-management
description: Use when adding or reorganizing agents and departments.
---

# Agent Team Management
Manage agent rosters and department structure using the team-management tools. This covers team setup and assignments, not implementation work inside a project.

## When to Use

- The user asks to add, remove, or reorganize agents or departments.
- The user asks to assign agents to departments or formalize team ownership.

## Procedure

1. Call `list_team_setup` to inspect the authorized teams, bot IDs, and model catalog. Call `list_bots` when you need the live reachable roster for assignments.
2. Identify genuine specialist gaps from the ongoing work and existing team; avoid duplicating roles that are already covered.
3. Prepare one complete setup proposal with all named specialists and their profile or model changes, then call `propose_team_setup` once.
4. After the proposal is applied, call `list_team_setup` to confirm the resulting structure. Use `coordinate_bots` with exact bot IDs from `list_bots` only when assigning concrete work.
5. Report what was confirmed and distinguish a proposal from a completed change.

## Pitfalls

- Use team-management tools to inspect and change team state; do not search or edit project or memory files as a substitute for a roster or department change, because those files are not authoritative. If the required team-management tools are unavailable, explain the blocker and do not claim the team changed.
- Do not infer that a proposal was applied; verify with `list_team_setup` before reporting agents or departments as added.
- Avoid repeatedly restating possible interpretations of a broad request; inspect the current setup, then present a concrete proposal or ask only for a choice that blocks it.

## Verification

Confirm the requested agents and departments appear in the updated `list_team_setup` result before reporting completion.
