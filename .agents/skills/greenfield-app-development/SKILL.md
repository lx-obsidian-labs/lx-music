---
name: greenfield-app-development
description: Use when building a new application from scratch as the user's own code.
---

# Greenfield App Development

Build a new application in a fresh project location, following the user's requested ownership and scope. This skill covers starting and validating the foundation, not reverse-engineering or enhancing an existing repository.

## When to Use

- The user asks to build an app from scratch or start fresh.
- The user distinguishes their own implementation from copying or cloning an existing project.
- The user asks to work with a team on a new app.

## Procedure

1. Resolve whether the user wants a new implementation or a copy/port of an existing project. Follow an explicit request to start from scratch; do not clone upstream source.
2. Create the project in a fresh folder and scaffold the requested stack. Keep the implementation original and use existing projects only as references when authorized and requested.
3. For UI-led or visual-priority builds, research the target interface and accessibility requirements before implementation; record the visual specification and WCAG acceptance criteria, then build to them.
4. Build the smallest working foundation before assigning team work. Then delegate bounded, independent slices and provide clear file hand-offs.
5. After delegated work returns, inspect each hand-off against the destination project, integrate the missing changes, and verify the destination files reflect them before testing.
6. Add focused tests for core logic that can be tested independently, and run them alongside the relevant typechecks and build. Add CI for these checks when repository setup is in scope. Report what passed and clearly identify deferred work.
7. When asked to package, configure the repository's packaging script and verify the resulting platform artifact exists in the configured output directory, matches the current app version, and can be launched before reporting it complete; after launching, verify the installed UI and requested features against the acceptance criteria rather than treating source metadata or documentation as proof that a fresh artifact was produced.
8. For UI discrepancies, compare the destination source, the produced build artifact, and the actually launched installed UI. Trace missing visible elements to their components and styles, repair the source or packaging path that caused the difference, rebuild, reinstall or relaunch, and verify the rendered result against the shared reference before reporting the fix.

## Pitfalls

- Do not interpret a request to recreate an app as permission to clone its repository; confirm the intended approach when unclear, because copying and original implementation are different scopes.
- Do not start parallel implementation before establishing the project foundation; shared structure and file boundaries prevent conflicting work.
- Do not claim packaging or release readiness based only on a successful app build; report those as deferred unless verified.

## Verification

Confirm the requested typechecks and build pass, and distinguish verified capabilities from unfinished packaging or release work.
