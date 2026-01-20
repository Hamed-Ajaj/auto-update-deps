#!/usr/bin/env bash
set -e

# ---------------- DEFAULTS ----------------
PROJECTS_DIR="$HOME/workshop-projects"
SCRIPT_PATH="$(realpath "$0")"
CRON_TAG="# auto-update-deps"

DAY=""
TIME="10:00"
SAFE_MODE=false

# Make cron-safe PATH
export PATH="$HOME/.local/bin:$HOME/.pnpm:$HOME/.npm-global/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

# ---------------- HELP ----------------
print_usage() {
  echo "Usage:"
  echo "  $0 run [--safe] [--path /path/to/projects]"
  echo "  $0 install-cron --day sunday|monday|... --time HH:MM [--safe] [--path /path/to/projects]"
  echo "  $0 run-and-install --day sunday|monday|... --time HH:MM [--safe] [--path /path/to/projects]"
  echo "  $0 uninstall-cron"
}

# ---------------- HELPERS ----------------
day_to_cron() {
  case "$1" in
    sunday) echo "0" ;;
    monday) echo "1" ;;
    tuesday) echo "2" ;;
    wednesday) echo "3" ;;
    thursday) echo "4" ;;
    friday) echo "5" ;;
    saturday) echo "6" ;;
    *) return 1 ;;
  esac
}

# ---------------- CORE ----------------
run_updates() {
  echo "Starting update run at $(date)"
  echo "Scanning $PROJECTS_DIR"
  echo "Safe mode: $SAFE_MODE"
  echo ""

  find "$PROJECTS_DIR" \
    -type d \( \
      -name node_modules -o \
      -name .pnpm -o \
      -name .git -o \
      -name .vite -o \
      -name dist -o \
      -name build -o \
      -name .output \
    \) -prune -o \
    -name package.json -type f -print | while read -r pkg; do

    dir="$(dirname "$pkg")"

    echo "Updating $dir"
    cd "$dir" || continue

    if [ -f "pnpm-lock.yaml" ]; then
      PM="pnpm"
      INSTALL_CMD="CI=true pnpm install --no-frozen-lockfile"
      echo "Using pnpm"
    elif [ -f "bun.lockb" ]; then
      PM="bun"
      INSTALL_CMD="bun install"
      echo "Using bun"
    else
      PM="npm"
      INSTALL_CMD="npm install"
      echo "Using npm"
    fi

    if [ "$SAFE_MODE" = true ]; then
      ncu -u --target minor
    else
      ncu -u
    fi

    eval "$INSTALL_CMD"
    echo ""
  done

  echo "Finished at $(date)"
}

# ---------------- CRON ----------------
install_cron() {
  if [ -z "$DAY" ]; then
    echo "Error: --day is required"
    exit 1
  fi

  CRON_DAY=$(day_to_cron "$DAY") || {
    echo "Invalid day: $DAY"
    exit 1
  }

  HOUR=$(echo "$TIME" | cut -d: -f1)
  MIN=$(echo "$TIME" | cut -d: -f2)

  if [[ -z "$HOUR" || -z "$MIN" ]]; then
    echo "Invalid time format. Use HH:MM"
    exit 1
  fi

  echo "Installing cron job: $DAY at $TIME (safe=$SAFE_MODE, path=$PROJECTS_DIR)"

  (crontab -l 2>/dev/null | grep -v "$CRON_TAG"
   echo "$MIN $HOUR * * $CRON_DAY $SCRIPT_PATH run $([ "$SAFE_MODE" = true ] && echo "--safe") --path \"$PROJECTS_DIR\" >> \"$HOME/deps-update.log\" 2>&1 $CRON_TAG") | crontab -

  echo "Cron job installed."
}

uninstall_cron() {
  echo "Removing cron job..."
  crontab -l 2>/dev/null | grep -v "$CRON_TAG" | crontab -
  echo "Cron job removed."
}

# ---------------- ARG PARSING ----------------
COMMAND="$1"
shift || true

while [[ "$1" != "" ]]; do
  case "$1" in
    --day)
      shift
      DAY=$(echo "$1" | tr '[:upper:]' '[:lower:]')
      ;;
    --time)
      shift
      TIME="$1"
      ;;
    --safe)
      SAFE_MODE=true
      ;;
    --path)
      shift
      PROJECTS_DIR=$(eval echo "$1")
      ;;
    *)
      echo "Unknown option: $1"
      print_usage
      exit 1
      ;;
  esac
  shift || true
done

# ---------------- COMMAND ROUTER ----------------
case "$COMMAND" in
  run)
    run_updates
    ;;
  install-cron)
    install_cron
    ;;
  run-and-install)
    run_updates
    install_cron
    ;;
  uninstall-cron)
    uninstall_cron
    ;;
  *)
    print_usage
    ;;
esac
