# Persistent Memory

Local per-project persistent memory for OpenCode sessions through the
`@knikolov/opencode-plugin-simple-memory@^2` plugin.

Pointers: [AGENTS.md](../../../AGENTS.md) (global rules) and
[TESTING.md](../../../TESTING.md) (living verification outline).

## Locked decisions

| Decision | Choice | Why |
|---|---|---|
| Plugin | `@knikolov/opencode-plugin-simple-memory@^2` | Simple, local project memory with plain logfmt files; MIT; V2-compatible; no vector database, account, or cloud service |
| Scope | Per project, stored under `<project>/.opencode/memory/` | Keeps memories isolated to one project; there is no cross-project store |
| Automatic behavior | `autoLoad: true`, `autoSave: false` | Relevant memories are injected automatically; `autoSave` is off because live OpenCode 2.6.6 testing showed the V2 `prompt` hook saved unrelated tool/edit text containing `remember ...`, so durable facts are saved explicitly with `memory_remember` |
| Config ownership | Repo `opencode.json` is a minimal base config copied conflict-first | Keeps provider and credential settings out of the repo; an existing config is reported as a conflict and its `plugins` entry is merged by hand |
| Plugin lifecycle | OpenCode fetches and loads the npm package; the installer only copies the config template | Keeps the installer offline and avoids executing package installation itself |
| Memory hygiene | `.opencode/memory/` is plain text and stays project-local; keep it gitignored and out of shared repositories | Memory may contain session-derived context and is not encrypted |
| Trust boundary | Memory files are untrusted project input; audit existing files and disable `autoLoad`/`autoSave` for untrusted projects | `autoLoad` injects matching project files into system context, so committed memory files could carry prompt injection |
| Existing config handling | Installer treats an existing customized `opencode.json` as satisfied once the plugin package and both automatic options are present, and keeps it untouched | Avoids overwriting provider settings while still allowing the installer to proceed and update the other targets |

## What shipped

- `opencode.json` — minimal global config template enabling the plugin with `autoLoad: true` and `autoSave: false`.
- `install.sh` — conflict-first check and install target for `~/.config/opencode/opencode.json` alongside `AGENTS.md` and `agents/reviewer.md`; a customized config with the plugin package and both automatic options is reported as configured and kept untouched. The skills are installed separately from their own repos.
- `README.md` — documents the plugin, per-project storage, merge guidance for existing configs, and verification command.
- `SECURITY.md` — adds the third-party plugin and plain-text memory files to the threat model.
- `.gitignore` — ignores `.opencode/memory/` created if an OpenCode session runs in this repo.
- `TESTING.md` — touched gates and live-verify boxes.

## Live-pass session notes

- Installed the plugin entry in the local `~/.config/opencode/opencode.json` while preserving the existing provider configuration.
- OpenCode 2.6.6 `opencode plugin list` reported `knikolov.simple-memory 2.0.0` from `@knikolov/opencode-plugin-simple-memory@^2`.
- OpenCode V2 loaded the plugin live after the config save without restarting the Desktop service and exposed the `memory_*` tools in the session tool catalog.
- Initial `autoSave: true` testing wrote three unrelated multi-KB entries (README/tool text containing `remember ...`) to `.opencode/memory/2026-12-20.logfmt`; the accidental file was removed and `autoSave` was set to `false` in both the local config and repo template. `autoLoad: true` remains enabled.
- Clean-config install check/copy verified in a temporary `OPENCODE_CONFIG_DIR`; an existing customized config with the plugin entry, `autoLoad: true`, and `autoSave: false` is reported as `OK plugin configured (keeping existing)` and kept untouched, while a config missing the entry or required options reports a conflict. Live `install.sh --check` and `--install` both exit 0 while keeping the merged local `opencode.json` untouched.
- code-review-gate: Passed (no blocking findings) after fix rounds covering existing-config installer flow, untrusted memory-file threat model, repo `.gitignore`, partial-option conflict coverage, and switching `autoSave` to false after live over-capture testing.

## Related links

- [Plugin source (ApplauseLab/opencode-plugin-simple-memory)](https://github.com/ApplauseLab/opencode-plugin-simple-memory); npm metadata links `cnicolov/opencode-plugin-simple-memory`, which redirects here
- [npm package](https://www.npmjs.com/package/@knikolov/opencode-plugin-simple-memory)
- [Code Review Gate](../code-review-gate/CODE-REVIEW-GATE.md)
