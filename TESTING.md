# TESTING.md — my-opencode-setup

Living outline of what has been **live-verified** on this machine. Shell
checks are a gate; they are not a substitute for installing and checking in
the real OpenCode environment.

## Gates

- [x] `AGENTS.md` mandates `elementary-coder` before code/doc work and commits
- [x] `AGENTS.md` mandates `code-review-gate` before done/commit/push/PR
- [x] `AGENTS.md` states the skip criteria and rule-27 audit integration
- [x] `agents/reviewer.md` uses `mode: subagent` with an allowlist: only `read`, `glob`, `grep`, and `external_directory` are allowed; `edit`, `shell`, `subagent`, network, `execute`, `skill`, and unknown actions are denied
- [x] `agents/reviewer.md` is a thin adapter that follows the installed skill's fixed prompt templates (initial, follow-up, and verifier) and does not duplicate the checklist or audit rules
- [x] `AGENTS.md`, README, SECURITY, and the code-review-gate feature doc describe reviewer session reuse, 60% compaction with repeated compactions allowed, narrowed fresh reset triggers, main-agent 60% context checks/compaction with handoff, bounded task-diff scope with non-blocking `[backlog]` and a 3-round task budget with user escalation, and a separate fresh verifier session
- [x] This repo no longer vendors `skills/code-review-gate`; README references `archerallstars/code-review-gate` and its clone path
- [x] `opencode.json` enables `@knikolov/opencode-plugin-simple-memory@^2` with `autoLoad: true` and `autoSave: false`
- [x] `install.sh --check` includes `~/.config/opencode/opencode.json` as a conflict-first target
- [x] `install.sh --check` accepts an existing customized `opencode.json` once the simple-memory plugin package and both automatic options are present (verified in a temporary directory)
- [x] `install.sh --check` reports a conflict when an existing `opencode.json` lacks the simple-memory plugin entry (verified in a temporary directory)
- [x] `install.sh --check` reports a conflict when an existing `opencode.json` has the plugin entry but does not have `autoLoad: true` and `autoSave: false` (verified in a temporary directory)
- [x] `install.sh --install` keeps an existing plugin-configured `opencode.json` untouched (verified in a temporary directory)
- [x] `.gitignore` ignores `.opencode/memory/` (verified with `git check-ignore`)
- [x] `install.sh --check` runs and exits 0 when installed files match the repo
- [x] `install.sh --check` exits 2 and prints `CONFLICT:` when a target file differs (verified by temporary edit + restore)
- [x] `install.sh --install` copies `opencode.json` into a clean `OPENCODE_CONFIG_DIR`
- [x] `install.sh --install` exits non-zero without printing DONE when an install copy or mkdir fails (verified with an unwritable OPENCODE_CONFIG_DIR)
- [x] `docs/features/code-review-gate/CODE-REVIEW-GATE.md` keeps the required rule-27 sections
- [x] `docs/features/persistent-memory/PERSISTENT-MEMORY.md` keeps the required rule-27 sections
- [x] No secrets in tracked files (`auth.json`, keys, tokens, memory, logs, DB are not in the repo)

## Live-verify

- [x] `install.sh --install` copies `opencode.json`, `AGENTS.md`, and `agents/reviewer.md` into a clean `OPENCODE_CONFIG_DIR` without touching `skills/` (verified in a temporary directory)
- [ ] `~/.config/opencode/AGENTS.md` matches the repo after live `--install` (docs updated; pending live install after push)
- [ ] `~/.config/opencode/agents/reviewer.md` matches the repo after live `--install` (docs updated; pending live install after push)
- [ ] `~/.config/opencode/skills/code-review-gate` is a git clone of `archerallstars/code-review-gate` and not a file copied by this repo
- [x] `~/.config/opencode/opencode.json` has the simple-memory plugin entry merged alongside the existing provider configuration (`autoLoad: true`, `autoSave: false`)
- [x] `autoSave: false` prevented further automatic writes after the accidental multi-KB entries written while `autoSave` was true were removed from `.opencode/memory/`
- [x] `install.sh --check` on the live `~/.config/opencode` reports `OK plugin configured (keeping existing)` for `opencode.json` and `OK same` for `AGENTS.md` and `agents/reviewer.md` (exit 0)
- [x] `install.sh --install` on the live `~/.config/opencode` succeeds while keeping the existing `opencode.json` untouched
- [x] OpenCode 2.6.6 lists `knikolov.simple-memory 2.0.0` from `@knikolov/opencode-plugin-simple-memory@^2` (`opencode plugin list`)
- [x] OpenCode V2 loaded the plugin live after the config save without restarting the Desktop service (log `loading plugin`; `memory_*` tools in session tool catalog)
- [x] OpenCode lists the `reviewer` agent (`opencode debug agents`) with the allowlist permissions
- [x] OpenCode lists the `code-review-gate` skill (`/api/skill`)
- [ ] An OpenCode session actually loads `elementary-coder` automatically from the global rule
- [ ] An OpenCode session actually loads `code-review-gate` automatically before handoff and dispatches the `reviewer` subagent
- [ ] An OpenCode follow-up round reuses the same reviewer `sessionID` with `followup-prompt.md` (including after substantive behavior/estimator fixes), verifies prior findings, compacts at the 60% threshold as needed (repeatedly allowed), and resets a fresh session only on the narrowed reset triggers; verifier uses a separate fresh session
- [ ] A task-scoped OpenCode gate stops at the 3-round task budget or design/scope escalation point and asks the user instead of looping; out-of-scope findings are reported as `[backlog]` non-blocking items
- [x] OpenCode main-agent context usage is read from `/api/experimental/session/$OPENCODE_SESSION_ID/context/usage`, and main-session compaction queues through `/api/session/$OPENCODE_SESSION_ID/compact` (verified in a scratch session on this machine; threshold crossing remains a prompt rule)
- [ ] A clean audit pass writes a rule-27 `AUDIT-REPORT` including the passed review record

## Not features

- A hard plugin/hook that blocks commits without a recorded gate pass
- Automatic pull/update daemon
- Windows installer (script is Bash, using `local` and `cp -a`)
- Live sync of `~/.config/opencode` credentials or provider config
- Auto-merging the simple-memory plugin entry into an existing `opencode.json` with custom provider settings (conflict-first reports it; merge the `plugins` entry by hand)
- Cross-project or cloud memory storage

## Repo hygiene

- [x] README links `SECURITY.md` and `TESTING.md`
- [x] LICENSE is Unlicense
- [x] `elementary-coder` and `code-review-gate` are installed separately and referenced by their repo URLs
