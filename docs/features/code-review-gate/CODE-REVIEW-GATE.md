# Code Review Gate

Mandatory post-change review gate for OpenCode: reviews the task diff by
default, starts a fresh read-only `reviewer` session for round 1, reuses it
for follow-up rounds with 60% context compaction, bounds normal gate tasks to
3 review rounds with user escalation, and uses a separate fresh adversarial
verifier. Integrated with elementary-coder's audit rules.

Pointers: [AGENTS.md](../../../AGENTS.md) (global rules) and
[TESTING.md](../../../TESTING.md) (living verification outline).

## Locked decisions

| Decision | Choice | Why |
|---|---|---|
| Skill vs. elementary-coder | Separate `code-review-gate` skill | elementary-coder is the coding standard; the gate is the post-change workflow with its own trigger, reviewer subagent, and permissions |
| Skill source | Standalone [archerallstars/code-review-gate](https://github.com/archerallstars/code-review-gate) repo, cloned into `~/.config/opencode/skills/code-review-gate`; this setup repo references it only | One source of truth for the skill and its fixed prompt templates; setup repos only carry harness-specific adapter files |
| Review criteria | Fixed `reviewer-prompt.md` + `followup-prompt.md` + `verifier-prompt.md` templates; mandatory estimator-vs-actor table; base-vs-head guard/refusal regression check; adversarial verifier pass on sensitive diffs; separate non-blocking findings; `learnings.md` patterns | The main agent may not paraphrase the rubric or filter out concrete non-blocking issues; a compiler/code comment cannot excuse a behavior regression; sensitive estimator changes get a second fresh attacker |
| Reviewer lifecycle | Fresh read-only `reviewer` session for round 1; same session reused for follow-up rounds with `followup-prompt.md`; proactive compaction at 60% of the model context window (about 600k on a 1M model) with repeated compactions allowed while target/scope stay the same; fresh session only on target/scope changes, architecture/design-contract or security trust-model changes, contradictions/material misses, after at most 3 follow-up rounds in one primary reviewer session (only after a user-approved extension beyond the normal 3-round task budget), audit pass, or compaction failure/lost state; separate fresh adversarial verifier | Reuse keeps context and prompt-cache benefits for speed and cost, while 60% compaction avoids context degradation; narrowed fresh triggers preserve independence and calibration without resetting after every substantive fix |
| Main-agent context | Before each reviewer/verifier dispatch and after large review reports, check main-session context at 60% and compact proactively with a private structured handoff; report fallback when compaction is unavailable/fails/loses state | Review loops grow the main context quickly; proactive compaction prevents review reports and diffs from crowding out implementation context |
| Review scope and round budget | Review the current task diff by default (pre-task HEAD as base; full PR/branch diff only for explicit full review/audit); findings within the task diff keep normal blocking calibration (including round-1 misses), while untouched pre-existing findings outside the diff not caused by its changes are non-blocking `[backlog]` unless Critical security/data-loss/crash reachable from changed code; normal gate tasks cap at 3 rounds total (initial + 2 follow-ups), not reset by fresh reviewer sessions; stop and ask the user before budget extension (max +2) or design/scope expansion | Prevents review-comment fixes from expanding into an unbounded full-PR audit and keeps genuine hard bugs blocking while deferring out-of-scope work |
| Reviewer adapter | `agents/reviewer.md` keeps only the read-only permissions and instructs the reviewer to follow the supplied skill prompt exactly | Avoids drift from the skill's fixed templates while keeping the harness permission boundary in the setup repo |
| Reviewer model | Fresh read-only `reviewer` session for round 1; same session reused for follow-up rounds with `followup-prompt.md` and compaction; fresh sessions only for narrowed reset triggers, audit, and verifier | Reuse keeps context and prompt-cache benefits for speed and cost, while fresh round 1 and verifier sessions preserve independent review and the main agent owns all edits |
| Reviewer permissions | Allowlist only `read`, `glob`, `grep`, `external_directory`; wildcard deny everything else | Prompt-injected reviewed content must not be able to spawn `general`/`explore`, run shell, edit files, fetch URLs, or execute code |
| Mandatory trigger | After implementation and verification, before done/commit/push/PR; after code-touching merges | Review the actual final diff, not a plan or stale diff |
| Skip criteria | Docs/comments/formatting-only with no runtime or contract change, generated/vendor-only, empty diff, explicit user skip; record reason | Avoid review noise for trivial text while making skips auditable |
| Same-round gate pass | Record in rule-24 Round Summary and touched feature docs; no `AUDIT-REPORT` or `BUG-REPORT` | Rule 27 keeps same-round fixes in code plus `TESTING.md` and feature docs |
| Separate audit pass | Write rule-27 `AUDIT-REPORT` with passed review record; bugs → `BUG-REPORT` then `BUG-FIX` with the same 8-hex id | Citation-stable record for completed-work review |
| Security and contract | Reviewer checks security on security-relevant diffs and verifies `SECURITY.md`/`TESTING.md`/comment accuracy; findings never go into `SECURITY.md` as a log | Independent check of developer-written threat model and contract docs without duplicating full elementary-coder style review |

## What shipped

- `AGENTS.md` — global OpenCode rules mandating `elementary-coder` before code/doc work and commits, and `code-review-gate` (installed separately from `archerallstars/code-review-gate`) before done/commit/push/PR, including fixed templates, reviewer session reuse/60% compaction with repeated compactions allowed, narrowed fresh-session reset triggers, main-agent 60% context checks/compaction with handoff, task-diff scope with non-blocking `[backlog]`, a 3-round task budget with user escalation, adversarial verifier pass, skip recording, and audit integration.
- `agents/reviewer.md` — read-only `mode: subagent` adapter with allowlisted permissions that follows the supplied initial, follow-up, or verifier prompt and its output format exactly.
- Standalone skill repo `archerallstars/code-review-gate` — owns `SKILL.md`, `reviewer-prompt.md`, `followup-prompt.md`, `verifier-prompt.md`, `learnings.md`, README, TESTING, and SECURITY. This setup repo no longer vendors `skills/code-review-gate/SKILL.md`.
- `install.sh` — conflict-first `--check` / `--install` Bash installer writing setup files under `~/.config/opencode`; it does not fetch or copy the skills.
- elementary-coder rule 27 upstream clarification (commit `3940939`) and mirrored copy in `my-mimocode-setup` (commit `465d76a`).

## Live-pass session notes

- Installed into `.config/opencode`; `opencode debug agents` lists `reviewer` with the allowlist permissions; `/api/skill` lists `code-review-gate`.
- Conflict-check path verified (exit 2 on differing file, restore to exit 0); install failure path verified to exit non-zero without printing DONE.
- This gate was used on its own setup repo diff before commit (initial review found permission, error-handling, and doc issues; all were fixed and re-reviewed).
- Bounded-gate update (2026-12-22): primary gate Passed in rounds 1-3 plus one user-approved extension round 4; fresh adversarial verifier Confirmed; no blocking findings; minor wording/wrap advisories reported.

## Related links

- [elementary-coder](https://github.com/archerallstars/elementary-coder)
- [code-review-gate](https://github.com/archerallstars/code-review-gate)
- [my-mimocode-setup](https://github.com/archerallstars/my-mimocode-setup)
