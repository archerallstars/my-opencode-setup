#!/usr/bin/env bash
# install.sh — install my-opencode-setup into the global OpenCode config.
#
# Conflict-first: --check is read-only. --install refuses to overwrite
# anything that differs from the repo until the user has chosen.
#
# Exit codes:
#   0  clean / success
#   2  conflicts found (ask the user; do not guess)
#   1  unexpected command failure under set -e (for example mkdir/cp error)

set -eu

# Customizable install paths and sources.
repository_root="$(cd "$(dirname "$0")" && pwd)"
install_mode="${1:---check}"
opencode_config_dir="${OPENCODE_CONFIG_DIR:-$HOME/.config/opencode}"
installed_opencode_config_file="$opencode_config_dir/opencode.json"
installed_agents_file="$opencode_config_dir/AGENTS.md"
installed_reviewer_agent_file="$opencode_config_dir/agents/reviewer.md"
installed_code_review_gate_file="$opencode_config_dir/skills/code-review-gate/SKILL.md"

# Conflict counter shared by the check helpers.
conflicts=0

# Print one line of install output.
report() {
    printf '%s\n' "$*"
}

# Record one conflict and increment the shared counter.
record_conflict() {
    conflicts=$((conflicts + 1))
    report "CONFLICT: $*"
}

# Return 0 when two files have identical content.
files_match() {
    cmp -s "$1" "$2"
}

# Return 0 when a config file already contains the simple-memory plugin package with autoLoad true and autoSave false.
simple_memory_plugin_configured() {
    local config_file="$1"

    if [ ! -f "$config_file" ]; then
        return 1  # config file is missing; plugin is not configured
    else
        if grep -qF '@knikolov/opencode-plugin-simple-memory' "$config_file" \
            && grep -qE '"autoLoad"[[:space:]]*:[[:space:]]*true' "$config_file" \
            && grep -qE '"autoSave"[[:space:]]*:[[:space:]]*false' "$config_file"; then
            return 0  # plugin package and both required automatic options are present
        else
            return 1  # plugin package or an automatic option is missing
        fi
    fi
}

# Check one repo file against its install target; report missing, same, or conflict.
check_install_file() {
    local source_file="$1"
    local destination_file="$2"

    if [ ! -f "$source_file" ]; then
        record_conflict "repo file missing: $source_file"
        return  # done after recording the missing repo file
    else
        if [ ! -e "$destination_file" ]; then
            report "OK missing (will install): $destination_file"
            return  # done after reporting the missing install target
        else
            if files_match "$source_file" "$destination_file"; then
                report "OK same: $destination_file"
                return  # done after reporting the matching install target
            else
                record_conflict "file differs: $destination_file"
                report "  repo:  $source_file"
                report "  local: $destination_file"
                return  # done after recording the differing install target
            fi
        fi
    fi
}

# Check the global OpenCode config target: missing or identical files install normally; an existing custom config passes when the simple-memory plugin entry is already configured.
check_opencode_config_file() {
    local source_file="$1"
    local destination_file="$2"

    if [ ! -f "$source_file" ]; then
        record_conflict "repo file missing: $source_file"
    elif [ ! -e "$destination_file" ]; then
        report "OK missing (will install): $destination_file"
    elif files_match "$source_file" "$destination_file"; then
        report "OK same: $destination_file"
    elif simple_memory_plugin_configured "$destination_file"; then
        report "OK plugin configured (keeping existing): $destination_file"
    else
        record_conflict "opencode.json requires the simple-memory plugin entry with autoLoad true and autoSave false: $destination_file"
        report "  merge the plugins entry from: $source_file"
    fi
}

# Back up one existing destination file before replacing it.
backup_if_exists() {
    local destination_file="$1"

    if [ -e "$destination_file" ]; then
        local backup_file="$destination_file.bak.$(date +%Y%m%d%H%M%S)"
        cp -a "$destination_file" "$backup_file"
        report "backed up: $destination_file -> $backup_file"
    else
        :
    fi
}

# Copy one repo file to its install target after backing up any differing existing copy; identical files are skipped.
install_one_file() {
    local source_file="$1"
    local destination_file="$2"

    mkdir -p "$(dirname "$destination_file")"
    if [ -e "$destination_file" ] && files_match "$source_file" "$destination_file"; then
        report "already installed (same): $destination_file"
    else
        backup_if_exists "$destination_file"
        cp "$source_file" "$destination_file"
        report "installed: $destination_file"
    fi
}

# Install the OpenCode config template when the target is missing, install already-identical files normally, keep an existing plugin-configured file, and abort if a changed config is neither.
install_opencode_config_file() {
    local source_file="$1"
    local destination_file="$2"

    if [ ! -e "$destination_file" ]; then
        install_one_file "$source_file" "$destination_file"
    elif files_match "$source_file" "$destination_file"; then
        install_one_file "$source_file" "$destination_file"
    elif simple_memory_plugin_configured "$destination_file"; then
        report "keeping existing plugin-configured: $destination_file"
    else
        record_conflict "opencode.json requires the simple-memory plugin entry with autoLoad true and autoSave false: $destination_file"
        return 1  # abort install when the existing config lost the required plugin entry or options after the check
    fi
}

# Run all conflict checks without writing anything.
run_check() {
    conflicts=0
    report "== my-opencode-setup conflict check =="
    report "opencode config: $opencode_config_dir"
    report ""
    check_opencode_config_file "$repository_root/opencode.json" "$installed_opencode_config_file"
    check_install_file "$repository_root/AGENTS.md" "$installed_agents_file"
    check_install_file "$repository_root/agents/reviewer.md" "$installed_reviewer_agent_file"
    check_install_file "$repository_root/skills/code-review-gate/SKILL.md" "$installed_code_review_gate_file"
    if [ "$conflicts" -eq 0 ]; then
        report ""
        report "RESULT: NO CONFLICTS."
        return 0  # clean check; caller may install
    else
        report ""
        report "RESULT: $conflicts CONFLICT(S)."
        report "Ask the user: keep-local / take-repo / merge / skip for each file."
        report "Nothing was written by this check."
        return 1  # conflicts found; caller must ask the user
    fi
}

# Copy all repo files to their install targets; caller must run from a normal command context so set -e stops on copy errors.
install_all_files() {
    install_opencode_config_file "$repository_root/opencode.json" "$installed_opencode_config_file"
    install_one_file "$repository_root/AGENTS.md" "$installed_agents_file"
    install_one_file "$repository_root/agents/reviewer.md" "$installed_reviewer_agent_file"
    install_one_file "$repository_root/skills/code-review-gate/SKILL.md" "$installed_code_review_gate_file"
}

# Entry point: route --check, --install, and unknown modes.
main() {
    case "$install_mode" in
        --check)
            if run_check; then
                exit 0  # clean check; no conflicts found
            else
                exit 2  # conflicts found; ask the user before installing
            fi
            ;;
        --install)
            report "== my-opencode-setup install (conflict check first) =="
            report ""
            if run_check; then
                report ""
                install_all_files
                report ""
                report "DONE. OpenCode config, global rules, reviewer agent, and code-review-gate skill are installed."
                report "Confirm with: opencode debug agents and opencode plugin list"
                exit 0  # install succeeded after a clean check
            else
                report ""
                report "ABORT install: $conflicts conflict(s). Ask the user before overwriting."
                exit 2  # conflicts blocked the install
            fi
            ;;
        *)
            report "Usage: $0 [--check|--install]"
            report "Unknown mode: $install_mode"
            exit 2  # invalid mode
            ;;
    esac
}

main "$@"
