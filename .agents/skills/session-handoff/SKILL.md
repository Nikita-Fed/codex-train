---
name: session-handoff
description: Create a structured handoff document for
  transferring an unfinished task to a new agent session.
  Use when the user asks to save working context, prepare
  a session handoff, or transfer work to another agent.
---

# Session Handoff

## Objective

Preserve the essential working context required to
continue an unfinished task in a new agent session.

## Workflow

1. Identify the current task, its goal and status.
2. Inspect the current Git branch, HEAD commit SHA
   and working tree status.
3. Collect relevant decisions, completed actions,
   verification results, blockers and open questions.
4. Identify the next permitted actions and relevant files.
5. Create or update HANDOFF.md in the repository root.
6. Review the document for completeness and consistency.
7. Report the result and any missing information.

## Required document sections

- Task and Goal
- Current Status
- Git State
- Decisions
- Completed Actions
- Verification Results
- Blockers and Open Questions
- Acceptance Criteria
- Next Permitted Actions
- Relevant Files

## Constraints

- Distinguish confirmed facts from assumptions.
- Distinguish approved decisions from proposals.
- Never invent missing information or test results.
- Do not copy the full conversation history.
- Keep the document concise and self-contained.
- Do not modify source code.
- Do not run builds or tests solely for the handoff.
- Do not include secrets or sensitive data.
- Do not commit or push without explicit permission.
- Ask before overwriting an unrelated existing handoff.

Write HANDOFF.md in the user's preferred language.