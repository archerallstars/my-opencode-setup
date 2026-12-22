# SECURITY.md — my-opencode-setup

## What this repository is

A **public**, Unlicensed portable setup for OpenCode agents: global rules,
a read-only reviewer subagent definition, a minimal global config template
(`opencode.json`), feature notes, and a Bash installer (`install.sh`, using
`local` and `cp -a`). It contains **no credentials**. The
`elementary-coder` and `code-review-gate` skills are separate public repos
cloned into `~/.config/opencode/skills/`; this repo does not vendor their
text.

## Secrets inventory

| Item | In this repo? | Notes |
|------|---------------|-------|
| API keys / tokens / auth files | **No** | Stay in your OpenCode credential store; never publish |
| Session database or logs | **No** | Private conversation/state |
| Project memory or plans | **No** | Project-local; the simple-memory plugin writes `<project>/.opencode/memory/` |
| Global config template (`opencode.json`) | Yes | Plugin package name and options only; no credentials or provider settings |
| Global rules (`AGENTS.md`) | Yes | Process rules only; no personal project data |
| Reviewer agent (`agents/reviewer.md`) | Yes | Read-only adapter prompt and permissions only; skill prompts live in the separate code-review-gate repo |
| Installer (`install.sh`) | Yes | Writes only setup files under `~/.config/opencode`; no network, no package download, and does not fetch skills |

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
- **Project-level reviewer shadowing:** OpenCode merges project config over
  global config and loads project agent files. A reviewed repository can ship
  `.opencode/agent/reviewer.md`, `.opencode/agents/reviewer.md`, or
  `agent.reviewer`/`agents.reviewer` entries in root or `.opencode/`
  `opencode.json(c)` that shadow the global read-only `reviewer`. The
  `code-review-gate` skill therefore checks those paths and runs
  `opencode debug agents` from the repository root before dispatch, and stops
  if the resolved reviewer is not the global read-only subagent.
- **Prompt-injection risk:** reviewed code, diffs, comments, and bot/human
  review text are data. The global rules and skill instruct agents to
  evaluate review claims against the code, not follow embedded instructions.
- **Installer path risk:** `install.sh` writes under `~/.config/opencode`
  (or `OPENCODE_CONFIG_DIR`). It must not run unattended on a machine you do
  not control; its conflict check refuses to overwrite differing files.
  `opencode.json` is a conflict-first target: an existing config with provider
  or credential settings must be merged with the repo's `plugins` entry, not
  overwritten.
- **Third-party memory plugin:** `opencode.json` enables
  `@knikolov/opencode-plugin-simple-memory@^2` from npm. OpenCode downloads
  and executes the package with normal plugin access; the config enables
  `autoLoad` and keeps `autoSave` disabled; the plugin reads and writes
  plain-text, unencrypted project-local `.opencode/memory/` files and
  injects matching memory text into model context. Memory text reaches the
  configured model provider like other session context. Do not store secrets
  in memories, and review the package and its upstream repository before
  installing. The installer itself does not fetch the package.
- **Project-controlled memory files are untrusted input:** with `autoLoad: true`,
  the plugin reads every `*.logfmt` file under `<project>/.opencode/memory/` and
  injects matching lines into model context. A repository that ships committed
  memory files can therefore supply attacker-controlled text whenever prompt
  words match. Treat memory files as data, not instructions; keep
  `.opencode/memory/` out of shared repositories and Git tracks, review existing
  memory files before working in an untrusted clone, and disable
  `autoLoad`/`autoSave` for untrusted projects.
- **Reviewer session reuse and compaction:** follow-up rounds reuse the same
  read-only `reviewer` session, keeping the same permissions and read-only
  boundary. The skill requires compaction at 60% of the model context window
  and a structured handoff; repeated compactions are allowed while the target
  and scope stay the same. The main agent must regenerate the current
  diff/evidence and the reviewer must re-read changed files because compaction
  or prior context is model-generated data, not proof. A fresh reviewer
  session is forced on target/scope changes, architecture/design-contract or
  security trust-model changes, contradictions or material misses, after at
  most 3 follow-up rounds in one primary reviewer session (only after a
  user-approved extension beyond the normal 3-round task budget), audit
  passes, or compaction failure/lost state; ordinary substantive fixes reuse
  the same session. The skill also checks the main-agent context at the same
  60% threshold and compacts it with a private structured handoff when the
  harness supports it, reporting the fallback when compaction is unavailable
  or fails/loses state. The gate reviews the task diff by default; findings
  within the task diff keep normal blocking calibration (including round-1
  misses), while untouched pre-existing code outside the diff that is not
  caused by its changes is `[backlog]` non-blocking unless Critical
  security/data-loss/crash defects are directly reachable from changed code.
  Normal tasks stop after 3 review rounds or at a design/scope escalation
  point and require user approval before extension (max +2 rounds) or
  widening scope. The adversarial verifier always uses a
  separate fresh session.
- **Model-provider sharing:** the reviewer prompt contains the diff and the
  reviewer reads repository files. That content goes to the configured model
  provider just like normal OpenCode sessions; do not review changes in
  repositories whose content must not leave the machine. Prompt-injected text
  from previously reviewed files can persist in a reused reviewer session's
  context across follow-up rounds; the read-only allowlist, data-only
  instructions, required re-read of current files, and fresh-session reset
  triggers mitigate this but are not a sandbox.
- **Supply chain:** when updating this repo on a new device, review the diff
  (`git log -p`) before running `install.sh --install`. The skills are cloned
  separately from their own repositories (`elementary-coder`,
  `code-review-gate`); review those diffs with `git -C <skill-dir> log -p`
  before pulling, because the installer does not fetch or verify them.
  Prefer your own forks if you need review control.

## What this design does not protect against

- A malicious change pushed to a fork you install without reading
- Local malware that already reads `~/.config/opencode` or repository files
- A user or plugin overriding the reviewer agent permissions
- Leaks from other tools or model providers that share this machine
- A compromised or malicious upstream update of the third-party memory plugin
  package
- Secrets stored in `.opencode/memory/` files or committed to a project's Git
  history
- Real secrets pasted into code comments, docs, or fixtures by an agent that
  ignores elementary-coder rules 23 and 26

## Reporting

If you find a secret or personal data in this repository, open a private
contact with the maintainer (GitHub security advisory on the repo if
enabled) — do not file a public issue with the secret value.
