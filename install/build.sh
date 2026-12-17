#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# install/build.sh: build and install the MARSCOM APP station software on a bare Ubuntu or Debian
# box, from the public repos only, each at the commit in install/pins. docs/install-report.md
# records the last bare-box run.
#
#   bash install/build.sh [--dir DIR] [--jobs N] [--no-pc-ale]
#                         [--radio MODEL --ptt-line rts|dtr [-- RADIO-INSTALLER-FLAGS...]]
#   bash install/build.sh --radio-list
#
# Run it as your own user, not as root. It uses sudo for apt, for the service tables in
# /etc/greybeard-ale/services and for the operator screen in /opt/gale/web. Running it again is
# safe: it moves each repo to its pin and rebuilds.
#
#   --dir DIR     where the repos are cloned (default ~/marscom)
#   --jobs N      parallel compile jobs (default: the cores, at most one per 2 GB of memory)
#   --no-pc-ale   skip pc-ale-2, the PC-ALE 2.0 terminal
#   --radio MODEL also set up the radio side (gale-rx, and gale-key for a radio that transmits) for
#                 one radio, after the core is running. MODEL is a name from --radio-list. Needs
#                 --ptt-line. Not yet run on a real radio.
#   --ptt-line L  the radio's PTT line, rts or dtr. There is no default. Only with --radio
#   --            everything after a lone -- goes to the radio installer as it is, e.g.
#                 -- --cat-port /dev/serial/by-id/LINK --audio-card CARD. Only with --radio
#   --radio-list  clone greybeard-ale-public at its pin, print the radio models the installer
#                 offers, and stop. It changes nothing else and needs no sudo
#
# What it does, in order:
#    1. checks the system, installs install/packages.txt with apt, and checks Node and OpenSSL
#    2. clones greybeard-ale-public, phoenix_nest_mars and pc-ale-2, each at its pin
#    3. installs the public amateur service table in /etc/greybeard-ale/services
#    4. builds gale-web, the operator screen, into /opt/gale/web
#    5. builds greybeard-ale-public (the radio programs)
#    6. installs gale-tx and builds the 110A modem (greybeard-ale-public scripts/install_dev_modem.sh)
#    7. builds, tests and installs the message core for your user (phoenix_nest_mars
#       packaging/install.sh)
#    8. fills in the core's settings: the captures folder and the operator screen's port
#    9. builds pc-ale-2
#   10. starts the core as your user's service, when your login has a systemd user session
#   11. only with --radio: sets up the radio side (see below)
#
# Every sudo step comes before the long compiles, so sudo asks for a password at most once.
# A run again replaces the amateur table and the screen with the pinned versions, as an installer
# does (greybeard-ale-public docs/services.md); your settings and data are kept.
#
# Steps 3, 4 and 8 stand in for install steps the owning repos do not have yet, and step 7 builds
# the core with a job limit before its installer runs (see docs/install-report.md, findings 3-7).
# Each goes when its repo has the step.
#
# Without --radio it stops at a running core and operator screen and sets up no radio. With --radio
# it then runs greybeard-ale-public tools/radio_install.py (docs/radio-install.md) for that radio as
# step 11. That installer keys nothing, starts no service and writes no step marker: it ends at
# "ready for the steps" in docs/gale-tx.md. It does not write the amateur service table; step 3
# still does.
#
# Exit: 0 done, 1 a step failed (the last line says which; a failed radio step is 1 whatever its own
# code), 2 refused before changing anything. The radio installer's own codes are explained in the
# message: 0 ready, 1 failed part way, 2 refused, 3 not found.
set -euo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DIR="$HOME/marscom"
JOBS=""
PCALE=1
RADIO=""
PTT_LINE=""
LIST_ONLY=0
RADIO_ARGS=()
while [ $# -gt 0 ]; do
    case "$1" in
        --dir) [ $# -ge 2 ] || { echo "build.sh: --dir needs a folder" >&2; exit 2; }; DIR=$2; shift 2 ;;
        --jobs) [ $# -ge 2 ] || { echo "build.sh: --jobs needs a number" >&2; exit 2; }; JOBS=$2; shift 2 ;;
        --no-pc-ale) PCALE=0; shift ;;
        --radio) [ $# -ge 2 ] || { echo "build.sh: --radio needs a model name (see --radio-list)" >&2; exit 2; }; RADIO=$2; shift 2 ;;
        --ptt-line) [ $# -ge 2 ] || { echo "build.sh: --ptt-line needs rts or dtr" >&2; exit 2; }; PTT_LINE=$2; shift 2 ;;
        --radio-list) LIST_ONLY=1; shift ;;
        --) shift; RADIO_ARGS=("$@"); break ;;
        -h|--help) sed -n '3,58p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "build.sh: unknown option $1 (try --help)" >&2; exit 2 ;;
    esac
done

case "$PTT_LINE" in ""|rts|dtr) ;; *) echo "build.sh: --ptt-line is rts or dtr, not $PTT_LINE" >&2; exit 2 ;; esac
if [ -n "$RADIO" ]; then
    [[ "$RADIO" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || { echo "build.sh: --radio takes a model name such as ft897d (see --radio-list), not $RADIO" >&2; exit 2; }
    [ -n "$PTT_LINE" ] || { echo "build.sh: --radio needs --ptt-line rts or dtr; there is no default. Nothing was changed" >&2; exit 2; }
else
    [ -z "$PTT_LINE" ] || { echo "build.sh: --ptt-line is only for --radio. Nothing was changed" >&2; exit 2; }
    [ ${#RADIO_ARGS[@]} -eq 0 ] || { echo "build.sh: options after -- are only for --radio. Nothing was changed" >&2; exit 2; }
fi
[ "$LIST_ONLY" = 0 ] || [ -z "$RADIO" ] || { echo "build.sh: use --radio-list alone. Nothing was changed" >&2; exit 2; }

TOTAL_STEPS=10
[ -z "$RADIO" ] || TOTAL_STEPS=11

STEP="starting"
step() { STEP="$*"; echo "build.sh: == $*"; }
refuse() { echo "build.sh: refused: $*. Nothing was changed" >&2; exit 2; }
on_exit() {
    local rc=$?
    if [ "$rc" -ne 0 ] && [ "$rc" -ne 2 ]; then
        echo "build.sh: FAILED (exit $rc) in: $STEP. Fix that and run build.sh again (it is safe to)" >&2
    fi
}
trap on_exit EXIT

# ---- --radio-list: the models, from the pinned installer, and stop ------------------------------
pin_of() { awk -v n="$1" '$1 == n {print $2, $3, $4}' "$HERE/pins"; }
clone_at() {
    local name=$1 url branch commit
    read -r url branch commit <<< "$(pin_of "$name")"
    [ -n "$commit" ] || { echo "build.sh: $name has no pin in install/pins" >&2; return 1; }
    if [ -d "$DIR/$name/.git" ]; then
        if [ -n "$(git -C "$DIR/$name" status --porcelain --untracked-files=no)" ]; then
            echo "build.sh: $DIR/$name has local changes; commit or undo them, or use another --dir" >&2
            return 1
        fi
        git -C "$DIR/$name" fetch -q origin "$branch"
    else
        git clone -q --branch "$branch" "$url" "$DIR/$name"
    fi
    git -C "$DIR/$name" checkout -q --detach "$commit"
    [ "$(git -C "$DIR/$name" rev-parse HEAD)" = "$commit" ] || { echo "build.sh: $name is not at $commit" >&2; return 1; }
    echo "build.sh: $name at ${commit:0:12} ($branch)"
}
if [ "$LIST_ONLY" = 1 ]; then
    command -v git >/dev/null 2>&1 || refuse "git is needed to fetch the radio installer"
    command -v python3 >/dev/null 2>&1 || refuse "python3 is needed to run the radio installer"
    mkdir -p "$DIR"
    step "radio list: cloning greybeard-ale-public at its pin"
    clone_at greybeard-ale-public
    trap - EXIT
    python3 "$DIR/greybeard-ale-public/tools/radio_install.py" --list
    exit 0
fi

# ---- 1. checks, then packages -------------------------------------------------------------------
step "1/$TOTAL_STEPS checking the system"
[ "$(id -u)" -ne 0 ] || refuse "run it as your own user, not as root: it installs the core for the user who runs it"
command -v sudo >/dev/null 2>&1 || refuse "sudo is needed for apt and for /etc/greybeard-ale and /opt/gale"
command -v apt-get >/dev/null 2>&1 || refuse "this script is for Ubuntu or Debian (apt-get not found)"
. /etc/os-release
case " ${ID:-} ${ID_LIKE:-} " in
    *" debian "*|*" ubuntu "*) ;;
    *) refuse "this script is for Ubuntu or Debian; this box runs ${PRETTY_NAME:-an unknown system}" ;;
esac
[ -r "$HERE/pins" ] && [ -r "$HERE/packages.txt" ] || refuse "install/pins and install/packages.txt must sit beside build.sh"
case "$JOBS" in
    "") CORES=$(nproc)
        MEM_GB=$(awk '/^MemTotal:/ {print int($2 / 1048576)}' /proc/meminfo)
        BY_MEM=$(( MEM_GB / 2 )); [ "$BY_MEM" -ge 1 ] || BY_MEM=1
        JOBS=$(( CORES < BY_MEM ? CORES : BY_MEM )) ;;
    *[!0-9]*|0) refuse "--jobs needs a whole number above 0" ;;
esac
echo "build.sh: ${PRETTY_NAME:-}, $(nproc) cores, ${JOBS} compile jobs, repos in $DIR"

step "1/$TOTAL_STEPS installing packages (sudo apt-get), then checking Node and OpenSSL"
mapfile -t PKGS < <(grep -vE '^[[:space:]]*(#|$)' "$HERE/packages.txt")
sudo apt-get update -qq
# The radio installer needs pyserial as well; it is added only for --radio, so a plain run installs
# exactly what packages.txt lists.
[ -z "$RADIO" ] || PKGS+=(python3-serial)
sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-upgrade "${PKGS[@]}"
# Releases older than the tested one fail late without these: gale-web needs Node 18 or later, and
# the core needs OpenSSL 3.
NODE_MAJOR=$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)
[ "$NODE_MAJOR" -ge 18 ] || { echo "build.sh: Node $NODE_MAJOR from apt is too old: gale-web needs 18 or later (tested: Ubuntu 24.04)" >&2; exit 1; }
SSL_MAJOR=$(openssl version 2>/dev/null | awk '{split($2, v, "."); print v[1] + 0}')
[ "${SSL_MAJOR:-0}" -ge 3 ] || { echo "build.sh: OpenSSL 3 is needed for the message core; this box has $(openssl version 2>/dev/null || echo none)" >&2; exit 1; }

# ---- 2. clones at the pins ----------------------------------------------------------------------
step "2/$TOTAL_STEPS cloning the public repos at their pins"
mkdir -p "$DIR"
clone_at greybeard-ale-public
clone_at phoenix_nest_mars
[ "$PCALE" = 0 ] || clone_at pc-ale-2

ALE="$DIR/greybeard-ale-public"
CORE="$DIR/phoenix_nest_mars/src/appliance-core"
export PATH="$HOME/.local/bin:$PATH"

# ---- 3. service tables --------------------------------------------------------------------------
step "3/$TOTAL_STEPS installing the amateur service table (sudo)"
sudo install -d -m 755 /etc/greybeard-ale/services
sudo install -C -m 644 "$ALE/plans/services/amateur.json" /etc/greybeard-ale/services/amateur.json

# ---- 4. the operator screen ---------------------------------------------------------------------
step "4/$TOTAL_STEPS building gale-web, the operator screen"
( cd "$ALE/apps/gale-web" && npm ci --no-audit --no-fund --loglevel=error && npm run build >/dev/null )
sudo install -d -m 755 /opt/gale/web
sudo cp -r "$ALE/apps/gale-web/dist/." /opt/gale/web/

# ---- 5, 6. the radio programs, gale-tx and the modem --------------------------------------------
step "5/$TOTAL_STEPS building greybeard-ale-public"
cmake -S "$ALE" -B "$ALE/build" -DCMAKE_BUILD_TYPE=Release >/dev/null
cmake --build "$ALE/build" -j"$JOBS" >/dev/null

step "6/$TOTAL_STEPS installing gale-tx and building the 110A modem"
M110A_JOBS=$JOBS "$ALE/scripts/install_dev_modem.sh"

# ---- 7. the message core ------------------------------------------------------------------------
step "7/$TOTAL_STEPS building, testing and installing the message core"
# The core's installer builds with an unlimited job count, which runs a small box out of memory.
# Building first in the same build folder, with the limit, leaves it nothing to compile.
CORE_BUILD="${XDG_CACHE_HOME:-$HOME/.cache}/phoenix-nest-mars/build"
cmake -S "$CORE" -B "$CORE_BUILD" -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$HOME/.local" >/dev/null
cmake --build "$CORE_BUILD" -j"$JOBS" >/dev/null
"$CORE/packaging/install.sh"

# ---- 8. the core's settings ---------------------------------------------------------------------
step "8/$TOTAL_STEPS filling in the core's settings"
CONF="$HOME/.config/phoenix-nest-mars/appliance.conf"
CAPTURES="$DIR/captures"
mkdir -p "$CAPTURES"
# Only lines still as the example has them are changed; a value you set is kept.
sed -i -E "s|^captures[[:space:]]*=[[:space:]]*$|captures = $CAPTURES|" "$CONF"
sed -i -E "s|^#[[:space:]]*web-port[[:space:]]*=[[:space:]]*4101[[:space:]]*$|web-port = 4101|; s|^#[[:space:]]*web-root[[:space:]]*=[[:space:]]*/opt/gale/web[[:space:]]*$|web-root = /opt/gale/web|" "$CONF"
grep -E '^(captures|tx-cmd|web-port|web-root)[[:space:]]*=' "$CONF" | sed 's/^/build.sh:   /'

# ---- 9. pc-ale-2 --------------------------------------------------------------------------------
if [ "$PCALE" = 1 ]; then
    step "9/$TOTAL_STEPS building pc-ale-2"
    # Its .ai-rules submodule is private, so only the two public submodules are fetched.
    git -C "$DIR/pc-ale-2" submodule update --init --force greybeard-ale-public phoenix_nest_mars
    for s in build-core build-ale build-host; do
        echo "build.sh:   pc-ale-2 scripts/$s.sh"
        ( cd "$DIR/pc-ale-2" && CMAKE_BUILD_PARALLEL_LEVEL=$JOBS "scripts/$s.sh" >/dev/null )
    done
else
    step "9/$TOTAL_STEPS pc-ale-2 skipped (--no-pc-ale)"
fi

# ---- 10. start ----------------------------------------------------------------------------------
step "10/$TOTAL_STEPS starting the core"
appliance-core --config "$CONF" --check | sed 's/^/build.sh:   /'
if systemctl --user show-environment >/dev/null 2>&1; then
    systemctl --user enable --now appliance-core
    systemctl --user restart appliance-core
    echo "build.sh: the core runs as your service appliance-core"
else
    echo "build.sh: no systemd user session in this login; after you log in, run: systemctl --user enable --now appliance-core"
fi

# ---- 11. the radio side, only with --radio -------------------------------------------------------
if [ -n "$RADIO" ]; then
    step "11/$TOTAL_STEPS setting up the radio side for $RADIO with tools/radio_install.py"
    RC=0
    python3 "$ALE/tools/radio_install.py" --radio "$RADIO" --ptt-line "$PTT_LINE" ${RADIO_ARGS[@]+"${RADIO_ARGS[@]}"} || RC=$?
    case "$RC" in
        0) echo "build.sh: the radio installer finished (exit 0): ready for the steps. Nothing was keyed." ;;
        1) echo "build.sh: the radio installer failed part way (its exit 1). Fix what it printed and run build.sh again with the same options" >&2 ;;
        2) echo "build.sh: the radio installer refused (its exit 2): a bad argument, an unknown model or a missing package. It changed nothing" >&2 ;;
        3) echo "build.sh: the radio installer found nothing to use (its exit 3): no radio, no answer from it, no sound card, or ports it cannot choose between. It changed nothing" >&2 ;;
        *) echo "build.sh: the radio installer ended with exit $RC" >&2 ;;
    esac
    if [ "$RC" -ne 0 ]; then
        echo "build.sh: the core and the operator screen are installed; only the radio step failed" >&2
        exit 1
    fi
fi

trap - EXIT
cat <<DONE
build.sh: done.
build.sh: next: give the station its call:   ~/.local/bin/appliance-cli setup YOUR-CALL
build.sh: (in a new terminal, after you log out and back in, plain appliance-cli works too)
build.sh: the operator screen is on this box at http://127.0.0.1:4101/
build.sh: to keep the core running with nobody logged in:   sudo loginctl enable-linger $(id -un)
DONE
if [ -n "$RADIO" ]; then
    cat <<DONE
build.sh: the radio side is set up for $RADIO and ready for the steps. Its services are enabled but not started:
build.sh: they start at the next plug-in of the radio's USB cable or the next boot, with the radio on a dummy load.
build.sh: next: the first step on the operator screen, as greybeard-ale-public docs/gale-tx.md ("The steps on the screen") and docs/radio-install.md say.
build.sh: not yet run on a real radio; nothing was keyed.
DONE
else
    cat <<DONE
build.sh: no radio is set up. To add one later, run build.sh again with --radio MODEL --ptt-line rts|dtr (models: build.sh --radio-list).
DONE
fi
