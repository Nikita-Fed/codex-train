---
name: java-code-review
description: Review uncommitted changes, a specific commit, or a branch diff in Java projects, especially Spring Boot. Use for independent, read-only code reviews that report actionable defects with evidence and severity.
---

# Java Code Review

## 1. Select the Git scope

Identify the repository, review target and comparison base. Read applicable repository instructions. Pin historical refs to commit IDs before inspecting files.

- **Uncommitted:** review the net tracked changes against HEAD and include untracked, non-ignored files. Inspect staged and unstaged layers separately when the user requests them or when they differ materially. In an unborn repository, use staged and unstaged layers plus untracked files.
- **Commit:** compare the commit to its sole parent, or use the empty tree for a root commit. For a merge commit, use the parent specified by the user. Ask which parent to use if the base is ambiguous.
- **Branches:** compare the merge base of base and target to the target. For an explicit tip-to-tip request, compare the two tips. If there are several merge bases, resolve the baseline explicitly. Report the comparison and resolved IDs.

Prefer [get-git-review-context.sh](scripts/get-git-review-context.sh) to collect Git context. Select `--mode WorkingTree` (default), `--mode Commit --commit <ref> [--parent <ref>]`, or `--mode Branch --base <ref> --target <ref> [--tip-to-tip]`. Pass `--repository <path>` if the review repository differs from the current directory. The script emits scope headings and patches to stdout and lists untracked paths separately. Read relevant untracked contents directly.

From this skill's directory on Linux or macOS, invoke the helper with `bash ./scripts/get-git-review-context.sh` and the selected options. On Windows, invoke Git Bash via its absolute installation path from PowerShell. A bare `bash` can select WSL.

```powershell
& 'C:/Program Files/Git/bin/bash.exe' './scripts/get-git-review-context.sh' --repository 'C:/path with spaces/repo' --mode WorkingTree
```

If Bash or the helper is unavailable, or the helper exits nonzero, discard partial output and fall back to the same scope using `git --no-optional-locks` from the repository root:

- Working tree: `diff --no-ext-diff --no-textconv HEAD --`, `diff --cached --no-ext-diff --no-textconv --`, `diff --no-ext-diff --no-textconv --` and `ls-files --others --exclude-standard`. If HEAD is absent, use the last three commands.
- Historical: resolve refs with `rev-parse --verify --end-of-options <ref>^{commit}` (quote revision expressions in the shell). Inspect parents with `rev-list --parents -n 1 <id>` and branch bases with `merge-base --all <base-id> <target-id>`. Run `diff --no-ext-diff --no-textconv <base-id> <target-id> --`. For a root commit use `diff-tree --root --no-commit-id -r -p --no-ext-diff --no-textconv <id> --`.

For historical review, read surrounding code, callers, configuration, and tests from the pinned base or target via `git show <id>:<path>`, `git grep ... <id> -- <pathspec>`, or `git ls-tree`. For staged-only review use index content via `git show :<path>`. Anchor report locations to the snapshot actually reviewed.

## 2. Follow the changed behavior

Read the Git diff and inspect relevant untracked files before opening any reference. Treat this Skill's own resources as review tooling unless the user explicitly requests their review. Exclude those paths from findings and list any such exclusions from the diff in the report. Trace affected entry points, callers, contracts, and failure paths in the reviewed revision. Open references by individual path only when the diff or a traced change makes them relevant. Add references as new relevant changes surface. Avoid wildcard loading.

- [Java](references/java.md) for Java behavior, language semantics, and concurrency.
- [Spring and database](references/spring-data.md) for framework wiring, transactions, SQL, persistence, and migrations.
- [Cross-cutting concerns](references/cross-cutting.md) when the diff affects a trust boundary, resource use, test coverage of changed behavior, or architectural contracts.

Perform the review independently of the implementation. Use a built-in review-agent only when requested and available, and check its findings against the same revision and evidence criteria.

## 3. Report actionable defects

Include defects introduced or exposed by the change. For each one verify a reachable scenario, its impact, and a direct link to the diff. Skip preferences and speculative findings. Record missing evidence as a review limitation. A missing test is actionable when it leaves a concrete, important changed behavior unguarded.

- **P0:** release-blocking impact such as widespread data loss or service unavailability.
- **P1:** serious regression in a realistic scenario requiring correction before merge.
- **P2:** concrete defect with bounded impact or additional triggering conditions.
- **P3:** concrete defect with minor impact.

Use [the report template](assets/review-report.md). Order findings by priority. Verify each file:line against the reviewed snapshot and prefer a changed line. For deletions cite and label the base line. If an exact line cannot be verified, give the file and closest confirmed location, and state why the line is unavailable. Report only checks actually performed.

Before sending, merge duplicate findings about the same defect. Verify that every remaining finding has a priority, title, location, problem with evidence, trigger, impact, and recommendation. Count the final list by severity (including zero counts) and reconcile each count and the total with the summary.

Keep the reviewed repository read-only, including the working tree, index, refs, and Git configuration. Avoid checkout, staging, and builds or tests that write there. Run mutating checks only in an isolated copy with separate authorization. Keep the report in the review response unless the user specifies a destination.
