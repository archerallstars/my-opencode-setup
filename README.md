# my-opencode-setup

Portable OpenCode agent setup: global rules that mandate `elementary-coder`
and `code-review-gate`, a read-only reviewer subagent, and the
`code-review-gate` skill. Unlicense (public domain).

## What is in this repo

| Path | Installs to | Purpose |
|------|-------------|---------|
| `AGENTS.md` | `~/.config/opencode/AGENTS.md` | Global OpenCode rules: mandatory `elementary-coder` and `code-review-gate` |
| `agents/reviewer.md` | `~/.config/opencode/agents/reviewer.md` | Fresh read-only reviewer subagent (allowlist: read/glob/grep/external_directory; edit, shell, subagent, network, execute denied) |
| `skills/code-review-gate/SKILL.md` | `~/.config/opencode/skills/code-review-gate/SKILL.md` | Mandatory post-change review gate and rule-27 audit integration |
| `docs/features/code-review-gate/CODE-REVIEW-GATE.md` | — | Living feature note (locked decisions, what shipped) |
| `install.sh` | — | Conflict-first Bash installer for the files above |

`elementary-coder` itself is installed separately from
[archerallstars/elementary-coder](https://github.com/archerallstars/elementary-coder)
into `~/.config/opencode/skills/elementary-coder`.

## Install

1. Clone this repo.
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
   when every target is missing or identical; after the user chooses, apply
   the chosen resolution manually and re-run `--check` and `--install`.
   Only proceed after they choose.

The installer writes only under `~/.config/opencode` (override with
`OPENCODE_CONFIG_DIR=<path>`). `--check` exits 0 on clean or 2 on conflicts;
`--install` exits 0 on success, 2 on conflicts, and non-zero (for example 1)
on an unexpected copy/mkdir error under `set -e`. OpenCode reloads config,
skills, and agents live; use `/reload` if needed. Confirm with
`opencode debug agents` and the `/api/skill` endpoint.

## How the mandatory review gate works

- **`elementary-coder` mandate:** load the skill before creating or editing
  code, tests, config, `TESTING.md`, `SECURITY.md`, `docs/features/`, audit
  files, or preparing a git commit.
- **`code-review-gate` mandate:** run it after implementation and
  verification, before declaring work done, committing, pushing, or opening a
  PR. It dispatches the fresh read-only `reviewer` subagent on the final diff.
  The main agent owns all edits: fix valid blocking findings, re-run tests,
  update contract docs, and re-review after substantive changes.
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
[SECURITY.md](SECURITY.md) (skill/config text and installer; no runtime
credentials). Feature notes: [docs/features/code-review-gate/CODE-REVIEW-GATE.md](docs/features/code-review-gate/CODE-REVIEW-GATE.md).

## License

[Unlicense](LICENSE) — public domain. Use it however you want.
