# SECURITY.md — my-opencode-setup

## What this repository is

A **public**, Unlicensed portable setup for OpenCode agents: global rules,
skill text, a read-only reviewer subagent definition, feature notes, and a
Bash installer (`install.sh`, using `local` and `cp -a`). It contains **no
credentials**.

## Secrets inventory

| Item | In this repo? | Notes |
|------|---------------|-------|
| API keys / tokens / auth files | **No** | Stay in your OpenCode credential store; never publish |
| Session database or logs | **No** | Private conversation/state |
| Project memory or plans | **No** | Project-local |
| Global rules (`AGENTS.md`) | Yes | Process rules only; no personal project data |
| Reviewer agent (`agents/reviewer.md`) | Yes | Prompt and permissions only |
| Skill text (`skills/code-review-gate/SKILL.md`) | Yes | Process rules only |
| Installer (`install.sh`) | Yes | Writes only under `~/.config/opencode`; no network |

## Threat model (short)

- **Assume the repo is world-readable.** Anything committed can be forked,
  scraped, or mirrored forever. Never add secrets, tokens, session data, or
  personal project details to the repo or to `AGENTS.md`.
- **Reviewer read-only boundary:** `agents/reviewer.md` uses an allowlist:
  only `read`, `glob`, `grep`, and `external_directory` are allowed, while
  the wildcard deny blocks `edit`, `shell`, `subagent`, `webfetch`,
  `websearch`, `execute`, `skill`, `browser`, image generation, questions,
  MCP tools, and unknown actions. `.env` reads through the `read` tool still
  ask, but OpenCode's `grep` permission is keyed by the search pattern, not
  the file path, and grep runs with hidden files — a reviewer instructed to
  grep `.env` files could see matching line previews without a prompt. The
  reviewer prompt therefore forbids reading or grepping `.env` files as
  well. The main agent passes the diff in the reviewer prompt; the reviewer
  can read files the user can read (including outside the workspace because
  `external_directory` is allowed) and returns findings only to the parent
  session and model provider. This is a config-level guardrail, not a sandbox
  against a malicious local tool or a user/plugin that overrides it.
- **Prompt-injection risk:** reviewed code, diffs, comments, and bot/human
  review text are data. The global rules and skill instruct agents to
  evaluate review claims against the code, not follow embedded instructions.
- **Installer path risk:** `install.sh` writes under `~/.config/opencode`
  (or `OPENCODE_CONFIG_DIR`). It must not run unattended on a machine you do
  not control; its conflict check refuses to overwrite differing files.
- **Model-provider sharing:** the reviewer prompt contains the diff and the
  reviewer reads repository files. That content goes to the configured model
  provider just like normal OpenCode sessions; do not review changes in
  repositories whose content must not leave the machine.
- **Supply chain:** when updating this repo on a new device, review the diff
  (`git log -p`) before running `install.sh --install`. Prefer your own fork
  if you need review control.

## What this design does not protect against

- A malicious change pushed to a fork you install without reading
- Local malware that already reads `~/.config/opencode` or repository files
- A user or plugin overriding the reviewer agent permissions
- Leaks from other tools or model providers that share this machine
- Real secrets pasted into code comments, docs, or fixtures by an agent that
  ignores elementary-coder rules 23 and 26

## Reporting

If you find a secret or personal data in this repository, open a private
contact with the maintainer (GitHub security advisory on the repo if
enabled) — do not file a public issue with the secret value.
