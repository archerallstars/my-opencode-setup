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

- [x] `install.sh --install` copies `opencode.json`, `AGENTS.md`, `agents/reviewer.md`, and `skills/code-review-gate/SKILL.md` into a clean `OPENCODE_CONFIG_DIR` (verified in a temporary directory)
- [x] `~/.config/opencode/AGENTS.md` matches the repo after install
- [x] `~/.config/opencode/agents/reviewer.md` matches the repo after install
- [x] `~/.config/opencode/skills/code-review-gate/SKILL.md` matches the repo after install
- [x] `~/.config/opencode/opencode.json` has the simple-memory plugin entry merged alongside the existing provider configuration (`autoLoad: true`, `autoSave: false`)
- [x] `autoSave: false` prevented further automatic writes after the accidental multi-KB entries written while `autoSave` was true were removed from `.opencode/memory/`
- [x] `install.sh --check` on the live `~/.config/opencode` reports `OK plugin configured (keeping existing)` for `opencode.json` and `OK same` for the other three targets (exit 0)
- [x] `install.sh --install` on the live `~/.config/opencode` succeeds while keeping the existing `opencode.json` untouched
- [x] OpenCode 2.6.6 lists `knikolov.simple-memory 2.0.0` from `@knikolov/opencode-plugin-simple-memory@^2` (`opencode plugin list`)
- [x] OpenCode V2 loaded the plugin live after the config save without restarting the Desktop service (log `loading plugin`; `memory_*` tools in session tool catalog)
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
- Auto-merging the simple-memory plugin entry into an existing `opencode.json` with custom provider settings (conflict-first reports it; merge the `plugins` entry by hand)
- Cross-project or cloud memory storage

## Repo hygiene

- [x] README links `SECURITY.md` and `TESTING.md`
- [x] LICENSE is Unlicense
- [x] `elementary-coder` is installed separately and referenced by its repo URL
