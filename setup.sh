
#!/usr/bin/env bash

# ============================================================
#       TERMUX SAMI AUTO SETUP & RUNNER
#       Python • Modules • Git • Auto Clone • Execute
#       Workspace: ~/glory
# ============================================================

set -Eeuo pipefail

# ---------- Colors ----------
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

# ---------- Configuration ----------
WORKSPACE="$HOME/glory"
REPO_URL="https://github.com/si8028372-svg/GLORY-BOT-.git"
REPO_DIR="$WORKSPACE/GLORY-BOT"

# ---------- Helpers ----------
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

# ---------- Error Handler ----------
trap 'fail "Script error on line $LINENO"' ERR

# ---------- Banner ----------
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

if [ -d "$WORKSPACE" ]; then
    skip "Workspace already exists — $WORKSPACE"
else
    mkdir -p "$WORKSPACE"
    ok "Workspace created"
fi

cd "$WORKSPACE"

info "Working directory: $(pwd)"

# ============================================================
# [1/5] STORAGE PERMISSION
# ============================================================

step "[1/5] Storage Permission"

if [ -d "$HOME/storage" ]; then
    skip "Storage already configured"
else
    info "Requesting storage permission..."

    if command -v termux-setup-storage >/dev/null 2>&1; then
        termux-setup-storage
        sleep 2
        ok "Storage permission requested"
    else
        warn "termux-setup-storage unavailable"
    fi
fi

# ============================================================
# [2/5] PYTHON & GIT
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
    skip "Python already installed — $(python --version)"
fi

if ! command -v git >/dev/null 2>&1; then
    info "Installing Git..."
    pkg install -y git
else
    skip "Git already installed"
fi

python -m pip install --upgrade pip || warn "pip update skipped"

ok "Python and Git ready"

# ============================================================
# [3/5] PYTHON MODULES
# ============================================================

step "[3/5] Python Modules"

MODULES=(
    "httpx"
    "aiohttp"
    "requests"
    "pycryptodome"
    "protobuf>=6.30.0"
    "protobuf-decoder"
    "google-play-scraper"
    "blackboxprotobuf>=1.0.1"
    "colorama>=0.4.6"
    "urllib3>=2.0.0"
)

for module in "${MODULES[@]}"; do

    info "Installing/checking $module"

    if python -m pip install "$module"; then
        ok "$module ready"
    else
        warn "$module installation failed"
    fi

done

ok "Module installation completed"

# ============================================================
# [4/5] GITHUB REPOSITORY
# ============================================================

step "[4/5] GitHub Repository"

info "Repository: $REPO_URL"

info "Checking GitHub connection..."

if ! git ls-remote "$REPO_URL" HEAD >/dev/null 2>&1; then

    fail "Cannot access GitHub repository"

    warn "Check internet connection"
    warn "Check repository URL"
    warn "Check repository visibility"

    exit 1
fi

ok "GitHub repository accessible"

if [ -d "$REPO_DIR" ]; then

    info "Existing repository found"

    rm -rf "$REPO_DIR"

    skip "Old repository removed"

fi

info "Cloning repository..."

if git clone --depth 1 "$REPO_URL" "$REPO_DIR"; then

    ok "Repository cloned successfully"

else

    fail "Failed to clone repository"

    exit 1

fi

# ============================================================
# [5/5] AUTOMATIC APPLICATION RUNNER
# ============================================================

step "[5/5] Executing Application"

cd "$REPO_DIR"

info "Checking application files..."

RUN_FILE=""

if [ -f "app.py" ]; then

    RUN_FILE="app.py"

elif [ -f "main.py" ]; then

    RUN_FILE="main.py"

elif [ -f "bot.py" ]; then

    RUN_FILE="bot.py"

else

    fail "No supported Python entry file found"

    info "Available files:"
    ls -la

    exit 1

fi

ok "Application found: $RUN_FILE"

# ---------- Requirements ----------
if [ -f "requirements.txt" ]; then

    info "Installing requirements.txt..."

    if python -m pip install -r requirements.txt; then
        ok "Requirements installed"
    else
        warn "Some requirements failed"
    fi

else

    skip "requirements.txt not found"

fi

# ---------- Start ----------
echo
echo -e "${CYN}${B}════════════════════════════════════════════════════${R}"
echo -e "${BG_G}${B}${WHT}           ▶ STARTING APPLICATION                  ${R}"
echo -e "${CYN}${B}════════════════════════════════════════════════════${R}"
echo

info "Working directory: $(pwd)"
info "Python version: $(python --version)"
info "Running: $RUN_FILE"

echo

python "$RUN_FILE"

# ---------- Finished ----------
echo
echo -e "${CYN}${B}════════════════════════════════════════════════════${R}"
ok "Application execution finished"
echo
