# TESTING.md — my-opencode-setup

Living outline of what has been **live-verified** on this machine. Shell
checks are a gate; they are not a substitute for installing and checking in
the real OpenCode environment.

## Gates

- [x] `AGENTS.md` mandates `elementary-coder` before code/doc work and commits
- [x] `AGENTS.md` mandates `code-review-gate` before done/commit/push/PR
- [x] `AGENTS.md` states the skip criteria and rule-27 audit integration
- [x] `agents/reviewer.md` uses `mode: subagent` with an allowlist: only `read`, `glob`, `grep`, and `external_directory` are allowed; `edit`, `shell`, `subagent`, network, `execute`, `skill`, and unknown actions are denied
- [x] `skills/code-review-gate/SKILL.md` has frontmatter `name` and clear `description`
- [x] `skills/code-review-gate/SKILL.md` includes the reviewer prompt, skip rules, correctness, security, tests, elementary-coder contract, estimator-vs-actor checks, and rule-27 audit mode
- [x] `install.sh --check` runs and exits 0 when installed files match the repo
- [x] `install.sh --check` exits 2 and prints `CONFLICT:` when a target file differs (verified by temporary edit + restore)
- [x] `install.sh --install` exits non-zero without printing DONE when an install copy or mkdir fails (verified with an unwritable OPENCODE_CONFIG_DIR)
- [x] `docs/features/code-review-gate/CODE-REVIEW-GATE.md` keeps the required rule-27 sections
- [x] No secrets in tracked files (`auth.json`, keys, tokens, memory, logs, DB are not in the repo)

## Live-verify

- [x] `install.sh --install` copies `AGENTS.md`, `agents/reviewer.md`, and `skills/code-review-gate/SKILL.md` into `~/.config/opencode`
- [x] `~/.config/opencode/AGENTS.md` matches the repo after install
- [x] `~/.config/opencode/agents/reviewer.md` matches the repo after install
- [x] `~/.config/opencode/skills/code-review-gate/SKILL.md` matches the repo after install
- [x] OpenCode lists the `reviewer` agent (`opencode debug agents`) with the allowlist permissions
- [x] OpenCode lists the `code-review-gate` skill (`/api/skill`)
- [ ] An OpenCode session actually loads `elementary-coder` automatically from the global rule
- [ ] An OpenCode session actually loads `code-review-gate` automatically before handoff and dispatches the `reviewer` subagent
- [ ] A clean audit pass writes a rule-27 `AUDIT-REPORT` including the passed review record

## Not features

- A hard plugin/hook that blocks commits without a recorded gate pass
- Automatic pull/update daemon
- Windows installer (script is Bash, using `local` and `cp -a`)
- Live sync of `~/.config/opencode` credentials or provider config

## Repo hygiene

- [x] README links `SECURITY.md` and `TESTING.md`
- [x] LICENSE is Unlicense
- [x] `elementary-coder` is installed separately and referenced by its repo URL
