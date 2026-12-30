# Shared helpers for install-agent-config and agent-doctor. Source, don't run.
# Keep compatible with bash 3.2 (macOS /bin/bash).

AGENT_HOME="$HOME/.agent"
VAULT="${AGENT_VAULT:-$HOME/vault}"
MACHINE_PROFILE_FILE="$AGENT_HOME/machine-profile"
LEGACY_PROFILE_FILE="$VAULT/reflection/agent/default-profile"

# Vault directories that may hold private profiles, in lookup order.
PRIVATE_DIR_CANDIDATES="$VAULT/reflection/agent $VAULT/life/agent"

validate_profile_name() {
  case "$1" in
    "" | *[!A-Za-z0-9._-]*)
      printf 'invalid profile name: %s\n' "$1" >&2
      return 1
      ;;
  esac
}

read_first_line() {
  local line=""
  [ -f "$1" ] || return 1
  IFS= read -r line < "$1" || [ -n "$line" ]
  [ -n "$line" ] || return 1
  printf '%s\n' "$line"
}

# Profile selection: AGENT_PROFILE, then the first argument, then this
# machine's ~/.agent/machine-profile, then the legacy vault default-profile,
# then "default". Prints "<profile> <source>".
resolve_profile() {
  local profile
  if [ -n "${AGENT_PROFILE:-}" ]; then
    validate_profile_name "$AGENT_PROFILE" || return 1
    printf '%s env\n' "$AGENT_PROFILE"
  elif [ -n "${1:-}" ]; then
    validate_profile_name "$1" || return 1
    printf '%s arg\n' "$1"
  elif profile="$(read_first_line "$MACHINE_PROFILE_FILE")"; then
    validate_profile_name "$profile" || return 1
    printf '%s machine\n' "$profile"
  elif profile="$(read_first_line "$LEGACY_PROFILE_FILE")"; then
    validate_profile_name "$profile" || return 1
    printf '%s legacy\n' "$profile"
  else
    printf 'default default\n'
  fi
}

# Prints the vault directory that holds {profile}.md, if any.
find_private_dir() {
  local dir
  for dir in $PRIVATE_DIR_CANDIDATES; do
    if [ -f "$dir/$1.md" ]; then
      printf '%s\n' "$dir"
      return 0
    fi
  done
  return 1
}

# Claude settings: claude/settings.{profile}.json if present, else the base file.
settings_file_for() {
  local agent_dir="$1" profile="$2"
  if [ -f "$agent_dir/claude/settings.$profile.json" ]; then
    printf '%s\n' "$agent_dir/claude/settings.$profile.json"
  else
    printf '%s\n' "$agent_dir/claude/settings.json"
  fi
}

# Reads `default_project_root: <root>` from a profile; defaults to reflection.
project_root_for() {
  local root=""
  if [ -f "$1" ]; then
    root="$(sed -n 's/^[[:space:]]*`\{0,1\}default_project_root:[[:space:]]*\([A-Za-z_-]*\).*/\1/p' "$1" | head -n 1)"
  fi
  case "$root" in
    reflection | life) printf '%s\n' "$root" ;;
    *) printf 'reflection\n' ;;
  esac
}

# Prints expected Antigravity skills.json content for a custom AGENT_VAULT.
antigravity_skills_json() {
  local path="$1/agent-sync/skills"
  path="${path//\\/\\\\}"
  path="${path//\"/\\\"}"
  printf '{\n  "entries": [\n    {\n      "path": "%s"\n    }\n  ]\n}\n' "$path"
}
