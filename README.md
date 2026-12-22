# my-opencode-setup

Portable OpenCode agent setup: global rules that mandate `elementary-coder`
and `code-review-gate`, a read-only reviewer subagent adapter, and a global
config template enabling per-project persistent memory with
`@knikolov/opencode-plugin-simple-memory`. The two skills themselves are
installed separately from their own repositories. Unlicense (public domain).

## What is in this repo

| Path | Installs to | Purpose |
|------|-------------|---------|
| `opencode.json` | `~/.config/opencode/opencode.json` | Minimal global config template enabling the `@knikolov/opencode-plugin-simple-memory@^2` plugin (`autoLoad: true`, `autoSave: false`) |
| `AGENTS.md` | `~/.config/opencode/AGENTS.md` | Global OpenCode rules: mandatory `elementary-coder` and `code-review-gate` |
| `agents/reviewer.md` | `~/.config/opencode/agents/reviewer.md` | Read-only reviewer subagent adapter for initial, follow-up, and verifier prompts (allowlist: read/glob/grep/external_directory; edit, shell, subagent, network, execute denied) |
| `docs/features/code-review-gate/CODE-REVIEW-GATE.md` | — | Living feature note (locked decisions, what shipped) |
| `docs/features/persistent-memory/PERSISTENT-MEMORY.md` | — | Living feature note for the simple-memory plugin setup |
| `.gitignore` | — | Ignores `.opencode/memory/` created when an OpenCode session runs in this repo |
| `install.sh` | — | Conflict-first Bash installer for the files above |

The skills are installed separately and referenced here by repository URL:

- `elementary-coder` — [archerallstars/elementary-coder](https://github.com/archerallstars/elementary-coder) into `~/.config/opencode/skills/elementary-coder`
- `code-review-gate` — [archerallstars/code-review-gate](https://github.com/archerallstars/code-review-gate) into `~/.config/opencode/skills/code-review-gate`

If an older copy of `~/.config/opencode/skills/code-review-gate` came from this
setup repo, move it out of the skills directory before cloning (`git clone`
refuses a non-empty destination and a backup with `SKILL.md` left under
`skills/` would still be discovered):

```bash
mv ~/.config/opencode/skills/code-review-gate ~/.config/opencode/code-review-gate.bak.$(date +%Y%m%d%H%M%S)
```

Then install both skills (skip an `elementary-coder` clone that is already
present):

```bash
git clone https://github.com/archerallstars/elementary-coder.git ~/.config/opencode/skills/elementary-coder
git clone https://github.com/archerallstars/code-review-gate.git ~/.config/opencode/skills/code-review-gate
```

Update either skill later with `git -C <skill-dir> pull`.

## Install

1. Clone this repo and install the two skills above into `~/.config/opencode/skills/`.
2. Run the read-only conflict check first:

   ```bash
   ./install.sh --check
   ```

3. If `--check` reports **NO CONFLICTS**, install:

   ```bash
   ./install.sh --install
   ```

4. If `--check` reports **CONFLICTS**, do **not** overwrite. List each
   conflict for the user and **ask what to do** (keep local, take repo,
   merge, or skip). The installer has no per-file flags and proceeds only
   when every target is missing or identical, except that an existing
   `opencode.json` already configured with the simple-memory plugin passes;
   after the user chooses, apply the chosen resolution manually and re-run
   `--check` and `--install`. Only proceed after they choose.

If `opencode.json` is the conflicting file, do **not** replace an existing
config that holds provider or credential settings. Merge the `plugins` array
entry from the repo's `opencode.json` into the local file. Once the plugin
package and both `autoLoad: true` and `autoSave: false` options are present,
`--check` reports `OK plugin configured (keeping existing)`, and `--install`
continues without overwriting the local config.

The installer writes only under `~/.config/opencode` (override with
`OPENCODE_CONFIG_DIR=<path>`). `--check` exits 0 on clean or 2 on conflicts;
`--install` exits 0 on success, 2 on conflicts, and non-zero (for example 1)
on an unexpected copy/mkdir error under `set -e`. OpenCode reloads config,
skills, and agents live; use `/reload` if needed. Confirm with
`opencode debug agents` and the `/api/skill` endpoint.

## Persistent project memory

`opencode.json` enables the third-party
[`@knikolov/opencode-plugin-simple-memory@^2`](https://www.npmjs.com/package/@knikolov/opencode-plugin-simple-memory)
plugin (MIT, source: [ApplauseLab/opencode-plugin-simple-memory](https://github.com/ApplauseLab/opencode-plugin-simple-memory);
the npm package metadata links `cnicolov/opencode-plugin-simple-memory`,
which redirects there) with `autoLoad: true` and `autoSave: false`.

- Memories live per project in `.opencode/memory/` as plain daily `logfmt`
  files; there is no cross-project store.
- `autoLoad` injects a compact relevant-memory block before responses when
  memories match the latest user message.
- `autoSave` is disabled (`autoSave: false`): in live OpenCode 2.6.6 testing,
  the plugin's V2 `prompt` hook matched the phrase `remember ...` inside
  tool/edit content and saved unrelated multi-KB entries. Save durable facts
  explicitly with the `memory_remember` tool (or ask the agent to remember
  something), and review or clean the store with `memory_list`,
  `memory_recall`, `memory_update`, `memory_forget`, `memory_export`,
  `memory_import`, `memory_compact`, and `memory_context`.
- The nine `memory_*` tools remain available for manual use.
- Memory files are project-controlled plain text, not instructions. With
  `autoLoad: true`, the plugin reads every `*.logfmt` file under
  `.opencode/memory/` and injects matching lines into system context; a cloned
  repository that ships committed memory files can therefore inject untrusted
  text. Add `.opencode/memory/` to the project's `.gitignore` proactively, do
  not commit memory files to shared repositories, review existing memory files
  in an untrusted clone, and disable `autoLoad`/`autoSave` for projects you do
  not trust.
- With `autoLoad` enabled, the plugin creates `.opencode/memory/` inside the
  project on context hooks even before any memory is saved. This repo's own
  `.gitignore` ignores `.opencode/memory/`.
- The installer only copies the config template; OpenCode fetches and loads the
  npm package from the config. OpenCode V2 reloads the plugin live after config
  changes (verified here); if it does not appear, restart OpenCode and confirm
  with `opencode plugin list` (expected ID `knikolov.simple-memory`).

## How the mandatory review gate works

- **`elementary-coder` mandate:** load the skill before creating or editing
  code, tests, config, `TESTING.md`, `SECURITY.md`, `docs/features/`, audit
  files, or preparing a git commit.
- **`code-review-gate` mandate:** run it after implementation and
  verification, before declaring work done, committing, pushing, or opening a
  PR. The skill lives in
  [archerallstars/code-review-gate](https://github.com/archerallstars/code-review-gate);
  this repo supplies the read-only `reviewer` subagent and global rule. The
  skill uses fixed verbatim prompt templates, a mandatory estimator-vs-actor
  table, base-vs-head guard/refusal regression checks, an adversarial
  verifier pass for sensitive diffs, and a learning log. It starts with a
  fresh read-only `reviewer` session, reuses that session for follow-up
  rounds with `followup-prompt.md`, compacts proactively at 60% of the model
  context window (about 600k tokens on a 1M model), and allows repeated
  compactions while the target and scope stay the same. It forces a fresh
  reviewer session only on target/scope changes, architecture/design-contract
  or security trust-model changes, reviewer contradictions or material
  misses, after at most 3 follow-up rounds in one primary reviewer session
  (only reachable after a user-approved extension beyond the normal 3-round
  task budget), for audit passes, or when compaction fails/loses state;
  ordinary substantive fixes reuse the same session. It also checks the
  main-agent session's context before each reviewer/verifier dispatch and
  after large review reports, compacting at the same 60% threshold with a
  private structured handoff when the harness supports it and reporting the
  fallback when compaction is unavailable, fails, or loses state. The gate
  is bounded: it reviews the task diff by default (pre-task HEAD as base, not
  the whole PR branch), reports pre-existing out-of-scope findings as
  non-blocking `[backlog]` items unless Critical security/data-loss/crash
  defects directly reachable from changed code, and caps a normal gate task
  at 3 review rounds total (initial + 2 follow-ups), not reset by fresh
  reviewer sessions. Follow-up rounds verify prior findings and review the
  full task diff; findings within the task diff keep normal blocking
  calibration (including round-1 misses), while new findings in untouched
  pre-existing code outside the task diff that are not caused by the changes
  stay in the backlog unless they are Critical security, data-loss, or crash
  defects directly reachable from the changed code. If blockers remain after
  round 3 or fixes require design/scope expansion, the main agent stops and
  asks the user how to proceed, including extending by at most 2 more rounds. The adversarial verifier always uses a
  separate fresh session. The main agent owns all edits: fix valid findings,
  report concrete non-blocking findings, re-run tests, update contract docs,
  and re-review after fixes.
- **Skip rules:** docs-only, comments-only, formatting-only, generated or
  vendor-only changes with no runtime/contract change, empty diffs, or an
  explicit user skip. Record the reason in the Round Summary; if unsure, run
  the gate.
- **Audit integration:** a same-round gate pass is recorded in the Round
  Summary and touched feature docs; it does not create rule-27 audit files. A
  separate audit pass writes `docs/features/<slug>/AUDIT-REPORT-…` (including
  the passed review record when clean), or `BUG-REPORT-…` then `BUG-FIX-…`
  with the same 8-hex id.
- **Security:** the reviewer checks security when the diff touches a
  security-relevant surface and verifies `SECURITY.md` still matches the
  threat model. Review findings never go into `SECURITY.md` as a log.

This repository’s own outline is [TESTING.md](TESTING.md). Threat model:
[SECURITY.md](SECURITY.md) (config text and installer; no runtime credentials).
Feature notes:
[docs/features/code-review-gate/CODE-REVIEW-GATE.md](docs/features/code-review-gate/CODE-REVIEW-GATE.md)
and
[docs/features/persistent-memory/PERSISTENT-MEMORY.md](docs/features/persistent-memory/PERSISTENT-MEMORY.md).

Related: [elementary-coder](https://github.com/archerallstars/elementary-coder),
[code-review-gate](https://github.com/archerallstars/code-review-gate),
[my-mimocode-setup](https://github.com/archerallstars/my-mimocode-setup).

## License

[Unlicense](LICENSE) — public domain. Use it however you want.
