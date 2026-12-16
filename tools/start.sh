#!/usr/bin/env bash
# start.sh - set up a fresh Debian/Ubuntu machine to work a mars-suite issue
# with an AI coding agent. Installs git and gh, signs in to GitHub, forks and
# clones the repo, installs the agent, and saves the issue's brief as BRIEF.md.
#
#   curl -fsSL https://raw.githubusercontent.com/Alex-Pennington/mars-suite/main/tools/start.sh | bash -s -- 22
#   curl -fsSL https://raw.githubusercontent.com/Alex-Pennington/mars-suite/main/tools/start.sh | bash -s -- --claude 22
set -euo pipefail

UPSTREAM="Alex-Pennington/mars-suite"
HEADING="## Brief for your AI agent"
ORIG_PATH="$PATH"

usage() {
  cat <<'EOF'
Usage: start.sh [--claude] <issue-number>

Sets up this machine to fix a mars-suite issue with an AI agent, then
prints what to type next. Debian/Ubuntu only. Safe to run again.

  <issue-number>  the mars-suite issue to work on (digits only)
  --claude        use Claude Code instead of GitHub Copilot CLI
  -h, --help      show this help

Copilot CLI works on the free Copilot plan.
Claude Code needs a paid Claude plan.
EOF
}

die() { echo "ERROR: $*" >&2; exit 1; }
step() { echo "==> $*"; }

# Print the contents of the first ``` fenced block after the brief heading.
extract_brief() {
  awk -v h="$HEADING" '
    { sub(/\r$/, "") }
    !seen { if ($0 == h) seen = 1; next }
    !open { if ($0 ~ /^```/) open = 1; next }
    $0 ~ /^```/ { exit }
    { print }
  '
}

parse_args() {
  AGENT=copilot ISSUE=""
  while [ $# -gt 0 ]; do
    case "$1" in
      -h|--help) usage; exit 0 ;;
      --claude) AGENT=claude ;;
      -*) usage >&2; die "unknown option: $1" ;;
      *) [ -z "$ISSUE" ] || die "only one issue number allowed"; ISSUE="$1" ;;
    esac
    shift
  done
  [ -n "$ISSUE" ] || { usage >&2; die "issue number required"; }
  case "$ISSUE" in *[!0-9]*) die "issue number must be digits only: $ISSUE" ;; esac
}

check_os() {
  [ -r /etc/os-release ] || die "cannot read /etc/os-release; Debian/Ubuntu only"
  local id id_like
  # shellcheck disable=SC1091
  id=$(. /etc/os-release && echo "${ID:-}")
  # shellcheck disable=SC1091
  id_like=$(. /etc/os-release && echo "${ID_LIKE:-}")
  case " $id $id_like " in
    *" debian "*|*" ubuntu "*) ;;
    *) die "this script supports Debian/Ubuntu only (found: ${id:-unknown})" ;;
  esac
}

setup_sudo() {
  SUDO=""
  if [ "$(id -u)" -ne 0 ]; then
    command -v sudo >/dev/null 2>&1 || die "not root and sudo is missing; run as root or install sudo"
    SUDO="sudo"
  fi
}

check_tty() {
  ( : </dev/tty ) 2>/dev/null ||
    die "no terminal available for login. Download the script and run it: curl -fsSLO https://raw.githubusercontent.com/$UPSTREAM/main/tools/start.sh && bash start.sh $ISSUE"
}

install_git_gh() {
  if command -v git >/dev/null 2>&1 && command -v gh >/dev/null 2>&1; then
    step "git and gh already installed"
    return
  fi
  step "Installing git and gh"
  $SUDO apt-get update
  $SUDO apt-get install -y git gh
}

github_login() {
  if gh auth status >/dev/null 2>&1; then
    step "Already signed in to GitHub"
  else
    step "Signing in to GitHub (follow the code shown, then approve in your browser)"
    gh auth login --hostname github.com --git-protocol https --web </dev/tty
  fi
  gh auth setup-git
}

fetch_brief() {
  step "Reading the brief from issue #$ISSUE"
  local state
  state=$(gh issue view "$ISSUE" -R "$UPSTREAM" --json state --jq .state) ||
    die "cannot read issue #$ISSUE in $UPSTREAM"
  [ "$state" = "OPEN" ] || die "issue #$ISSUE is not open ($state)"
  BRIEF=$(gh issue view "$ISSUE" -R "$UPSTREAM" --json body --jq .body | extract_brief)
  [ -n "$BRIEF" ] || die "issue #$ISSUE has no '$HEADING' section with a fenced block"
}

fork_and_clone() {
  local login fork
  login=$(gh api user --jq .login) || die "cannot read your GitHub login"
  fork="$login/mars-suite"
  if [ -d mars-suite/.git ]; then
    step "Reusing ./mars-suite"
    cd mars-suite
    git fetch
    step "Bringing your fork's main up to date with $UPSTREAM"
    gh repo sync "$fork" --source "$UPSTREAM" ||
      die "could not sync $fork with $UPSTREAM; fix or delete your fork on GitHub and rerun"
    git checkout main
    git pull --ff-only origin main ||
      die "local main cannot fast-forward; remove ./mars-suite and rerun this script"
  else
    if gh repo view "$fork" >/dev/null 2>&1; then
      step "Bringing your existing fork up to date with $UPSTREAM"
      gh repo sync "$fork" --source "$UPSTREAM" ||
        die "could not sync $fork with $UPSTREAM; fix or delete your fork on GitHub and rerun"
    fi
    step "Forking and cloning $UPSTREAM"
    gh repo fork "$UPSTREAM" --clone --remote
    cd mars-suite
  fi
  printf '%s\n' "$BRIEF" > BRIEF.md
  grep -qx 'BRIEF.md' .git/info/exclude 2>/dev/null || echo 'BRIEF.md' >> .git/info/exclude
}

# True when memory is under 1500 MB and no swap is active.
# Args (for tests): meminfo file, swap listing text.
needs_swap() {
  local meminfo="${1:-/proc/meminfo}" active kb
  active="${2-$(swapon --noheadings --show 2>/dev/null || true)}"
  kb=$(awk '/^MemTotal:/ { print $2 }' "$meminfo")
  [ -n "$kb" ] && [ "$kb" -lt $((1500 * 1024)) ] && [ -z "$active" ]
}

# Small machines hang when the agent starts; give them a swapfile.
ensure_swap() {
  needs_swap /proc/meminfo || return 0
  step "Adding 2 GB swap (this machine has under 1.5 GB of memory)"
  if [ ! -e /swapfile ]; then
    $SUDO fallocate -l 2G /swapfile 2>/dev/null ||
      $SUDO dd if=/dev/zero of=/swapfile bs=1M count=2048 status=none
    $SUDO chmod 600 /swapfile
    $SUDO mkswap /swapfile >/dev/null
  fi
  $SUDO swapon /swapfile
  grep -qE '^/swapfile[[:space:]]' /etc/fstab ||
    echo '/swapfile none swap sw 0 0' | $SUDO tee -a /etc/fstab >/dev/null
}

install_agent() {
  local bin=copilot
  [ "$AGENT" = claude ] && bin=claude
  export PATH="$HOME/.local/bin:$PATH"
  if command -v "$bin" >/dev/null 2>&1; then
    step "$bin already installed"
    return
  fi
  step "Installing $bin"
  if [ "$AGENT" = claude ]; then
    curl -fsSL https://claude.ai/install.sh | bash
  else
    curl -fsSL https://gh.io/copilot-install | bash
  fi
  export PATH="$HOME/.local/bin:/usr/local/bin:$PATH"
  command -v "$bin" >/dev/null 2>&1 ||
    die "$bin installed but not on PATH; open a new shell or add ~/.local/bin to PATH"
}

final_message() {
  echo
  echo "Setup done. Next:"
  echo "    cd mars-suite"
  if [ "$AGENT" = claude ]; then
    echo "    claude             (it asks you to sign in on first run)"
  else
    echo "    copilot"
    echo "    /login"
  fi
  echo "    then type: do the task in BRIEF.md"
  echo
  echo "Approve the commands it asks to run. It opens a pull request and reports its link."
  case ":$ORIG_PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) echo "If the command is not found, run: export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
  esac
}

main() {
  parse_args "$@"
  check_os
  setup_sudo
  check_tty
  install_git_gh
  github_login
  fetch_brief
  fork_and_clone
  ensure_swap
  install_agent
  final_message
}

# Run main unless sourced (tests source this file to call functions directly).
(return 0 2>/dev/null) || main "$@"
