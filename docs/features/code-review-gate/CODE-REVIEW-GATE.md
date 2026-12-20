# Code Review Gate

Mandatory post-change review gate for OpenCode, dispatched to a fresh
read-only `reviewer` subagent and integrated with elementary-coder's audit
rules.

Pointers: [AGENTS.md](../../../AGENTS.md) (global rules) and
[TESTING.md](../../../TESTING.md) (living verification outline).

## Locked decisions

| Decision | Choice | Why |
|---|---|---|
| Skill vs. elementary-coder | Separate `code-review-gate` skill | elementary-coder is the coding standard; the gate is the post-change workflow with its own trigger, reviewer subagent, and permissions |
| Reviewer model | Fresh read-only `reviewer` subagent | A different context catches what the implementer cannot see; the main agent owns all edits |
| Reviewer permissions | Allowlist only `read`, `glob`, `grep`, `external_directory`; wildcard deny everything else | Prompt-injected reviewed content must not be able to spawn `general`/`explore`, run shell, edit files, fetch URLs, or execute code |
| Mandatory trigger | After implementation and verification, before done/commit/push/PR; after code-touching merges | Review the actual final diff, not a plan or stale diff |
| Skip criteria | Docs/comments/formatting-only with no runtime or contract change, generated/vendor-only, empty diff, explicit user skip; record reason | Avoid review noise for trivial text while making skips auditable |
| Same-round gate pass | Record in rule-24 Round Summary and touched feature docs; no `AUDIT-REPORT` or `BUG-REPORT` | Rule 27 keeps same-round fixes in code plus `TESTING.md` and feature docs |
| Separate audit pass | Write rule-27 `AUDIT-REPORT` with passed review record; bugs → `BUG-REPORT` then `BUG-FIX` with the same 8-hex id | Citation-stable record for completed-work review |
| Security and contract | Reviewer checks security on security-relevant diffs and verifies `SECURITY.md`/`TESTING.md`/comment accuracy; findings never go into `SECURITY.md` as a log | Independent check of developer-written threat model and contract docs without duplicating full elementary-coder style review |

## What shipped

- `AGENTS.md` — global OpenCode rules mandating `elementary-coder` before code/doc work and commits, and `code-review-gate` before done/commit/push/PR, including skip recording and audit integration.
- `agents/reviewer.md` — read-only `mode: subagent` reviewer with allowlisted permissions and a structured `Code Review Gate` output format.
- `skills/code-review-gate/SKILL.md` — when to run/skip, diff collection, reviewer prompt (correctness, security, tests, elementary-coder contract, estimator-vs-actor), audit mode and red flags.
- `install.sh` — conflict-first `--check` / `--install` Bash installer writing under `~/.config/opencode`.
- elementary-coder rule 27 upstream clarification (commit `3940939`) and mirrored copy in `my-mimocode-setup` (commit `465d76a`).

## Live-pass session notes

- Installed into `.config/opencode`; `opencode debug agents` lists `reviewer` with the allowlist permissions; `/api/skill` lists `code-review-gate`.
- Conflict-check path verified (exit 2 on differing file, restore to exit 0); install failure path verified to exit non-zero without printing DONE.
- This gate was used on its own setup repo diff before commit (initial review found permission, error-handling, and doc issues; all were fixed and re-reviewed).

## Related links

- [elementary-coder](https://github.com/archerallstars/elementary-coder)
- [my-mimocode-setup](https://github.com/archerallstars/my-mimocode-setup)
