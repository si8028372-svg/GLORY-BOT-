
#!/usr/bin/env bash

# ============================================================
#       TERMUX SAMI AUTO SETUP & RUNNER
#       Python | Git | Modules | Repository | Auto Run
#       Workspace: ~/glory
# ============================================================

set -Eeuo pipefail

# ---------------- COLORS ----------------

R="\033[0m"
B="\033[1m"
D="\033[2m"

RED="\033[0;31m"
GRN="\033[0;32m"
YEL="\033[0;33m"
BLU="\033[0;34m"
MAG="\033[0;35m"
CYN="\033[0;36m"
WHT="\033[0;37m"
BG_G="\033[42m"

# ---------------- CONFIGURATION ----------------

WORKSPACE="$HOME/glory"

REPO_URL="https://github.com/si8028372-svg/GLORY-BOT-.git"

REPO_DIR="$WORKSPACE/GLORY-BOT"

# ---------------- HELPERS ----------------

ok() {
    echo -e "  ${GRN}${B}✔${R} ${GRN}$1${R}"
}

skip() {
    echo -e "  ${MAG}${B}↷${R} ${MAG}$1${R}"
}

warn() {
    echo -e "  ${YEL}${B}⚠${R} ${YEL}$1${R}"
}

fail() {
    echo -e "  ${RED}${B}✘${R} ${RED}$1${R}"
}

info() {
    echo -e "  ${CYN}${B}ℹ${R} ${WHT}$1${R}"
}

step() {
    echo -e "\n${BLU}${B}▶ $1${R}"
    echo -e "${D}────────────────────────────────────────────────────${R}"
}

# ---------------- ERROR HANDLER ----------------

trap 'fail "Error occurred at line $LINENO"' ERR

# ---------------- BANNER ----------------

banner() {

    clear 2>/dev/null || true

    echo -e "${CYN}${B}"

    cat <<'EOF'
  ╔══════════════════════════════════════════════════╗
  ║                                                  ║
  ║       🚀 TERMUX SAMI AUTO SETUP & RUNNER 🚀       ║
  ║                                                  ║
  ║       Python • Modules • Git • Execute           ║
  ║                                                  ║
  ╚══════════════════════════════════════════════════╝
EOF

    echo -e "${R}"
}

banner

# ============================================================
# [0/5] WORKSPACE
# ============================================================

step "[0/5] Preparing Workspace Folder"

mkdir -p "$WORKSPACE"

cd "$WORKSPACE"

ok "Workspace ready"

info "Working directory: $(pwd)"

# ============================================================
# [1/5] STORAGE PERMISSION
# ============================================================

step "[1/5] Storage Permission"

if [ -d "$HOME/storage" ]; then

    skip "Storage already configured"

else

    if command -v termux-setup-storage >/dev/null 2>&1; then

        info "Requesting storage permission..."

        termux-setup-storage

        sleep 2

        ok "Storage permission requested"

    else

        warn "Storage setup unavailable"

    fi

fi

# ============================================================
# [2/5] PYTHON AND GIT
# ============================================================

step "[2/5] Python Environment"

if ! command -v pkg >/dev/null 2>&1; then

    fail "Termux package manager not found"

    exit 1

fi

info "Updating package database..."

pkg update -y

if ! command -v python >/dev/null 2>&1; then

    info "Installing Python..."

    pkg install -y python

else

    skip "Python already installed"

    python --version

fi

if ! command -v git >/dev/null 2>&1; then

    info "Installing Git..."

    pkg install -y git

else

    skip "Git already installed"

fi

ok "Python and Git ready"


# ============================================================
# [3/5] PYTHON MODULES - TERMUX FIX
# ============================================================

step "[3/5] Python Modules"

# Do not upgrade pip in Termux
skip "Using Termux managed pip"

MODULES=(
    "httpx"
    "aiohttp"
    "requests"
    "pycryptodome"
    "protobuf>=7.35.1"
    "protobuf-decoder"
    "google-play-scraper"
    "colorama>=0.4.6"
    "urllib3>=2.0.0"
)

for module in "${MODULES[@]}"; do

    info "Installing $module"

    if python -m pip install --no-cache-dir "$module"; then
        ok "$module ready"
    else
        warn "$module installation failed"
    fi

done

# Verify Protobuf

if python -c "from google.protobuf import runtime_version"; then
    ok "Protobuf runtime compatible"
else
    warn "Protobuf runtime incompatible"
fi

ok "Module setup completed"

# ============================================================
# [4/5] GITHUB REPOSITORY
# ============================================================

step "[4/5] GitHub Repository"

info "Repository: $REPO_URL"

info "Checking GitHub connection..."

if ! git ls-remote "$REPO_URL" HEAD >/dev/null 2>&1; then

    fail "Cannot access GitHub repository"

    warn "Check URL, internet and repository permissions"

    exit 1

fi

ok "GitHub repository accessible"

# Remove only the cloned repository directory

if [ -d "$REPO_DIR" ]; then

    info "Existing repository found"

    rm -rf "$REPO_DIR"

    skip "Old repository removed"

fi

info "Cloning repository..."

if git clone --depth 1 "$REPO_URL" "$REPO_DIR"; then

    ok "Repository cloned successfully"

else

    fail "Repository cloning failed"

    exit 1

fi

# ============================================================
# [5/5] APPLICATION RUNNER
# ============================================================

step "[5/5] Executing Application"

# Set exact repository directory

if [ ! -d "$REPO_DIR" ]; then

    fail "Repository directory not found"

    exit 1

fi

cd "$REPO_DIR"

info "Current directory: $(pwd)"

# Detect entry file

RUN_FILE=""

if [ -f "$PWD/app.py" ]; then

    RUN_FILE="$PWD/app.py"

elif [ -f "$PWD/main.py" ]; then

    RUN_FILE="$PWD/main.py"

elif [ -f "$PWD/bot.py" ]; then

    RUN_FILE="$PWD/bot.py"

else

    fail "Python entry file not found"

    info "Available files:"

    ls -la

    exit 1

fi

ok "Application found: $(basename "$RUN_FILE")"

# Install project requirements

if [ -f "$PWD/requirements.txt" ]; then

    info "Installing requirements.txt..."

    if python -m pip install -r "$PWD/requirements.txt"; then

        ok "Requirements installed"

    else

        fail "Requirements installation failed"

        exit 1

    fi

else

    skip "requirements.txt not found"

fi

# Verify protobuf

if ! python -c "from google.protobuf import runtime_version" >/dev/null 2>&1; then

    fail "Protobuf runtime is incompatible"

    exit 1

fi

ok "Protobuf runtime verified"

# ============================================================
# START APPLICATION
# ============================================================

echo

echo -e "${CYN}${B}════════════════════════════════════════════════════${R}"

echo -e "${BG_G}${B}${WHT}             STARTING GLORY APPLICATION             ${R}"

echo -e "${CYN}${B}════════════════════════════════════════════════════${R}"

echo

info "Workspace: $WORKSPACE"

info "Repository: $REPO_DIR"

info "Python: $(python --version)"

info "Entry file: $RUN_FILE"

echo

# Execute application

python "$RUN_FILE"

# ============================================================
# FINISHED
# ============================================================

echo

echo -e "${CYN}${B}════════════════════════════════════════════════════${R}"

ok "Application execution finished"

echo
