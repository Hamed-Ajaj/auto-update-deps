# auto-update-deps

A local-first CLI tool that automatically keeps **all your JavaScript and TypeScript projects up to date**.

Instead of updating dependencies project by project, `auto-update-deps` scans a directory, detects your package manager, safely upgrades dependencies, and can **schedule itself** to run automatically using cron.

> Built for developers who want fresh dependencies without babysitting every repo.

---

## Table of Contents

* [Features](#features)
* [How It Works](#how-it-works)
* [Requirements](#requirements)
* [Installation](#installation)
* [Quick Start](#quick-start)
* [Commands](#commands)
* [Options](#options)
* [Scheduling with Cron](#scheduling-with-cron)
* [Logging](#logging)
* [Examples](#examples)
* [Folder Scanning Rules](#folder-scanning-rules)
* [Safety Notes](#safety-notes)
* [Troubleshooting](#troubleshooting)
* [Roadmap](#roadmap)
* [License](#license)

---

## Features

* 🔍 **Recursive project scanning**
  Finds `package.json` files in nested folders (client/server/monorepos).

* 📦 **Package manager detection**
  Automatically detects and uses:

  * `pnpm`
  * `bun`
  * `npm`

* 🛡 **Safe mode**
  Update only **patch and minor versions** to reduce the risk of breaking changes.

* ⚡ **Aggressive mode**
  Allow **major version upgrades** when you want to move fast.

* ⏰ **Built-in scheduling**
  Installs and removes its own cron job.

* 🧠 **Non-interactive installs**
  Works in automation without getting stuck on prompts.

* 📝 **Persistent logging**
  Saves output to a log file so you can review runs later.

* 🧩 **Path override**
  Point the tool at any directory, not just a fixed projects folder.

---

## How It Works

1. Scans a directory for `package.json` files
2. Skips junk folders like:

   * `node_modules`
   * `.git`
   * `.pnpm`
   * `.vite`
   * `dist`, `build`, `.output`
3. Enters each project directory
4. Detects which package manager is being used
5. Runs `npm-check-updates (ncu)` to update versions
6. Installs dependencies and updates lockfiles
7. Logs everything

If scheduled, cron runs the same command automatically on the day and time you choose.

---

## Requirements

* Linux or macOS
* Bash
* Node.js
* One of the following:

  * `npm`
  * `pnpm`
  * `bun`

You also need:

```bash
npm install -g npm-check-updates
```

> Windows users can run this via **WSL** or Git Bash. A native Node.js CLI version is planned.

---

## Installation

Clone the repository:

```bash
git clone https://github.com/your-username/auto-update-deps.git
cd auto-update-deps
```

Make the script executable:

```bash
chmod +x auto-update-deps.sh
```

---

## Quick Start

Run once in safe mode:

```bash
./auto-update-deps.sh run --safe --path ~/projects
```

Run now and schedule for every Sunday at 12:00:

```bash
./auto-update-deps.sh run-and-install --day sunday --time 12:00 --safe --path ~/projects
```

---

## Commands

### `run`

Runs dependency updates immediately.

```bash
./auto-update-deps.sh run [--safe] [--path /path/to/projects]
```

---

### `install-cron`

Installs a scheduled cron job.

```bash
./auto-update-deps.sh install-cron --day sunday --time 12:00 [--safe] [--path /path/to/projects]
```

---

### `run-and-install`

Runs updates immediately and installs a cron job in one command.

```bash
./auto-update-deps.sh run-and-install --day sunday --time 12:00 [--safe] [--path /path/to/projects]
```

---

### `uninstall-cron`

Removes the scheduled cron job.

```bash
./auto-update-deps.sh uninstall-cron
```

---

## Options

### `--safe`

Only upgrades **patch and minor versions**.

Recommended for scheduled runs.

---

### `--day`

Day of the week for the cron job.

Valid values:

```text
sunday, monday, tuesday, wednesday, thursday, friday, saturday
```

---

### `--time`

Time to run in `HH:MM` format.

Example:

```bash
--time 18:30
```

---

### `--path`

Directory to scan for projects.

Example:

```bash
--path /mnt/storage/dev-projects
```

---

## Scheduling with Cron

When installed, the tool adds a cron job like:

```text
0 12 * * 0 /home/user/auto-update-deps.sh run --safe --path "/home/user/projects"
```

This means:

* `0` → minute
* `12` → hour
* `*` → every day of month
* `*` → every month
* `0` → Sunday

The tool tags its cron entry so it can safely remove only its own job later.

---

## Logging

All cron output is saved to:

```bash
~/deps-update.log
```

View logs live:

```bash
tail -f ~/deps-update.log
```

---

## Examples

### Update everything now (safe mode)

```bash
./auto-update-deps.sh run --safe --path ~/work
```

---

### Weekly aggressive updates (allow majors)

```bash
./auto-update-deps.sh install-cron --day friday --time 18:00 --path ~/projects
```

---

### Run now and schedule

```bash
./auto-update-deps.sh run-and-install --day sunday --time 12:00 --safe --path ~/projects
```

---

## Folder Scanning Rules

The tool **will not enter** these directories:

* `node_modules`
* `.git`
* `.pnpm`
* `.vite`
* `dist`
* `build`
* `.output`

This prevents it from modifying installed dependencies or build artifacts.

---

## Safety Notes

* Always use `--safe` for scheduled jobs
* Review changes before committing
* Major version upgrades can introduce breaking changes
* This tool modifies `package.json` and lockfiles

Recommended workflow:

1. Let the tool run
2. Open the project
3. Run tests
4. Commit changes

---

## Troubleshooting

### `pnpm: command not found`

Cron runs with a limited PATH. The script already injects a safe PATH, but if this still happens, ensure pnpm is installed in one of these:

* `~/.pnpm`
* `/usr/local/bin`

---

### Lockfile errors

If you see:

```text
ERR_PNPM_OUTDATED_LOCKFILE
```

Make sure the script uses:

```bash
pnpm install --no-frozen-lockfile
```

---

### Nothing happens

Check that your path contains projects:

```bash
ls /your/path/*/package.json
```

---

## Roadmap

* Native Node.js + TypeScript CLI
* Windows Task Scheduler support
* Config file support (`.autodepsrc`)
* Summary report at the end of runs
* Desktop notifications

---

## License

MIT

---

## Author

Built by **Hamed Ajaj**

If this tool helped you, consider starring the repo and sharing it with other developers.
