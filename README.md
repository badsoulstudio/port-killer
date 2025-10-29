# 🚀 PortKiller - Process Port Killer

<div align="center">

[![GitHub stars](https://img.shields.io/github/stars/badsoulstudio/port-killer?style=for-the-badge&logo=github)](https://github.com/badsoulstudio/port-killer/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/badsoulstudio/port-killer?style=for-the-badge&logo=github)](https://github.com/badsoulstudio/port-killer/network)
[![GitHub issues](https://img.shields.io/github/issues/badsoulstudio/port-killer?style=for-the-badge&logo=github)](https://github.com/badsoulstudio/port-killer/issues)
[![GitHub release](https://img.shields.io/github/v/release/badsoulstudio/port-killer?style=for-the-badge&logo=github)](https://github.com/badsoulstudio/port-killer/releases)
[![License](https://img.shields.io/github/license/badsoulstudio/port-killer?style=for-the-badge)](LICENSE)
[![macOS](https://img.shields.io/badge/macOS-10.14+-blue?style=for-the-badge&logo=apple)](https://www.apple.com/macos)
[![Linux](https://img.shields.io/badge/Linux-Ubuntu%20%7C%20Fedora-orange?style=for-the-badge&logo=linux)](https://www.linux.org/)

**A powerful bash script that finds and kills all processes listening on local TCP ports**  
Perfect for closing development servers, API endpoints, and any local services running on your machine.

[Features](#-features) • [Installation](#-installation) • [Usage](#-usage) • [Contributing](./CONTRIBUTING.md) • [Changelog](./CHANGELOG.md)

</div>

---

A powerful bash script that finds and kills **all processes listening on local TCP ports**. Perfect for closing development servers, API endpoints, and any local services running on your machine. Supports React, Vue, Next.js, Angular, Express, Flask, Django, Spring Boot, Flutter, and all other development frameworks.

Built for macOS and Linux with Bash 3+ compatibility.

## ✨ Features

- 🔍 **Smart Process Discovery** - Uses `ss` on Linux (faster) or `lsof` as fallback
- 🎯 **Interactive Selection** - Beautiful fzf interface (when available) or manual input
- 🛡️ **Whitelist Protection** - Protect critical services from accidental termination
- 🔄 **Safe Kill Sequence** - SIGTERM → SIGINT → SIGKILL with appropriate delays
- 📊 **Detailed Information** - PID, Port, Uptime, CPU%, Memory%, Working Directory, Full Command
- 🚀 **Fast & Reliable** - Works on Bash 3+ (macOS default bash)
- 📝 **Comprehensive Logging** - All actions logged to `~/.process_killer.log`
- 🎨 **Colorful Output** - Optional colors for better readability

## 📋 Requirements

- Bash 3+ (macOS default is Bash 3)
- `lsof` (installed by default on macOS, available via package managers on Linux)
- `ps`, `awk`, `grep` (standard Unix tools)
- Optional: `fzf` for interactive selection (auto-detected)

## 🚀 Installation

### Method 1: Clone Repository (Recommended)

```bash
# Clone the repository
git clone https://github.com/badsoulstudio/port-killer.git
cd port-killer

# Make script executable
chmod +x s.sh

# Run it
./s.sh
```

### Method 2: Install as System Command

To use `ppk` command from anywhere:

```bash
# Option A: Create symlink
sudo ln -s $(pwd)/s.sh /usr/local/bin/ppk
sudo chmod +x /usr/local/bin/ppk

# Option B: Copy to system path
sudo cp s.sh /usr/local/bin/ppk
sudo chmod +x /usr/local/bin/ppk

# Now use from anywhere
ppk
```

### Method 3: Create Desktop Shortcut (macOS)

1. **Create a command file on Desktop:**

```bash
# Create the command file
cat > ~/Desktop/PortKiller.command << 'EOF'
#!/bin/bash
export PATH="$HOME/bin:$PATH"
cd /path/to/port-killer
exec ./s.sh
EOF

# Make it executable
chmod +x ~/Desktop/PortKiller.command
```

2. **Update the path** in the file to point to your actual installation directory.

3. **Double-click** `PortKiller.command` on your Desktop to run it.

**Note:** On first run, macOS may ask for permission. Go to System Preferences → Security & Privacy → General → Click "Open Anyway".

## ⚡ Quick Start

```bash
# Run interactively
./s.sh

# Or if installed as ppk
ppk

# List all processes (no prompt to kill)
./s.sh --list

# See what would be killed (dry run)
./s.sh --dry-run

# Kill even whitelisted processes (dangerous!)
./s.sh --force
```

## 📖 Usage

### Basic Usage

Run the script without any arguments for interactive mode:

```bash
./s.sh
```

The script will find and help you close **any local development server or service** running on TCP ports:
- React, Vue, Angular, Next.js development servers
- Express, Flask, Django, Spring Boot APIs
- Flutter, React Native development instances
- Any other process listening on a local port

**The script will:**
1. Find all TCP listening processes owned by you
2. Display detailed information about each process (Port, Command, Uptime, CPU, Memory)
3. **Wait for you to review the list** - Press Enter when ready
4. Allow you to select which processes to kill (fzf or manual selection)
5. Ask for final confirmation before killing

### With fzf

If you have `fzf` installed, you'll see an interactive fuzzy finder with simplified format:

```
[1] Port 3000 - node server
[2] Port 8000 - python manage
[3] Port 4000 - next dev [whitelist]
[4] Port 6379 - redis-server [whitelist]
```

- Shows **Port number and command name** (e.g., "node server", "flutter serve")
- Use `Tab` to select multiple processes
- Use `Enter` to confirm selection
- Use arrow keys to navigate
- Press `ESC` to cancel

### Without fzf

If `fzf` is not available, you'll see a simplified selection prompt:

```
Make selection:
  all = All | 1,3,5 = Selected | 1-5 = Range | n = Cancel

➤ Number/Option:
```

**Examples:**
- `all` - Kill all non-whitelisted processes
- `1,3,5` - Kill processes 1, 3, and 5
- `1-5` - Kill processes 1 through 5
- `2` - Kill process 2 only
- `n` or `q` - Cancel

### Command Line Options

#### `--list` or `-l`
List all processes without prompting to kill:

```bash
./s.sh --list
```

#### `--dry-run` or `-d`
Show what would be killed without sending any signals:

```bash
./s.sh --dry-run
```

#### `--force` or `-f`
Bypass whitelist protection (dangerous!):

```bash
./s.sh --force
```

#### `--help` or `-h`
Show help message:

```bash
./s.sh --help
```

## 🛡️ Whitelist System

The script protects critical services by default. Protected services include:
- Database servers (mysqld, postgres, mongod, redis-server)
- Container runtimes (dockerd, containerd)
- System services (systemd, launchd, sshd)
- Web servers (nginx, apache2, httpd)
- DNS services (mdnsresponder)

### Custom Whitelist

Create a file at `~/.ppk_whitelist` to protect your own development servers:

```bash
# React/Next.js Development Servers
npm.*start
npm.*dev
next.*dev
vite
react-scripts

# Vue Development
vue.*serve
npm.*run.*dev

# Flutter Development
flutter.*run
flutter.*serve

# Python Development (if you want to protect)
python.*manage.*runserver
python.*flask.*run
gunicorn
uvicorn

# Node.js Development
nodemon
pm2

# Hot reload tools
watchman
hot-reload
```

Each line is a regular expression pattern. Lines starting with `#` are comments and will be ignored.

**Examples:**
- `node` - Match any command containing "node"
- `npm.*start` - Match npm commands with "start" (e.g., `npm start`)
- `next.*dev` - Match Next.js dev server commands
- `flutter.*run` - Match Flutter run commands
- `^gunicorn$` - Match exactly "gunicorn" (use anchors for exact match)
- `vite` - Match Vite development server

**Common Use Cases:**
- Protect your main React/Next.js dev server: `next.*dev`
- Protect Flutter development: `flutter.*run`
- Protect all npm scripts: `npm.*`
- Protect specific port range: Not directly, but you can protect by command name

## 📊 Display Format

The script displays processes in a clear, organized format:

```
╔══════════════════════════════════════════════════════════════╗
║                   PROCESS PORT KILLER v1.1.0                 ║
║                   by BadSoul Studio © 2025                   ║
╚══════════════════════════════════════════════════════════════╝

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🧩 Found Processes:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[1] PID: 12345 Port: 3000
    Command: /usr/local/bin/node /path/to/server.js
    Uptime: 1:23:45  CPU: 2.5%  Memory: 1.8%
    Directory: /Users/dev/myproject

[2] PID: 67890 Port: 8000 (whitelist)
    Command: /usr/local/bin/python /path/to/django app
    Uptime: 0:45:12  CPU: 1.2%  Memory: 3.4%
    Directory: /Users/dev/api

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Total: 2 processes found

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📋 Detailed list shown above.
   Review the list and press Enter to make your selection.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

➤ Press Enter to continue selection (or 'n/q' to cancel):
```

## 🔄 Kill Sequence

For your safety, the script uses a three-step kill sequence:

1. **SIGTERM** - Graceful termination signal (waits up to 2 seconds)
2. **SIGINT** - Interrupt signal (waits 0.5 seconds)
3. **SIGKILL** - Force kill (last resort, not killable by process)

This gives the process time to clean up and exit gracefully.

## 📝 Logging

All script activity is logged to `~/.process_killer.log`:

```
[2025-01-20 14:30:15] === PortKiller v1.1.0 started ===
[2025-01-20 14:30:15] Created temporary directory: /tmp/PortKiller.ABC123
[2025-01-20 14:30:16] Collected processes using lsof
[2025-01-20 14:30:20] Attempting to kill PID 12345 (node)
[2025-01-20 14:30:20] Successfully killed PID 12345 with SIGTERM
[2025-01-20 14:30:20] Killed 1 process(es) successfully
[2025-01-20 14:30:20] Script completed successfully
```

## 🔧 Troubleshooting

### "Missing required tools"
Install the missing tool using your package manager:

```bash
# macOS
brew install lsof

# Ubuntu/Debian
sudo apt-get install lsof

# Fedora/RHEL
sudo dnf install lsof
```

### "Permission denied"
The script only kills processes owned by you. To kill system processes, run with elevated privileges:

```bash
sudo ./s.sh
```

**Warning:** Running as root will show all processes on the system, not just yours.

### "Process still running after SIGKILL"
This is extremely rare. Try checking if the process is in an uninterruptible sleep state:

```bash
ps aux | grep <PID>
```

Look at the STAT column. If it shows 'D' or 'Z', the process is in a special state.

## 💡 Examples

### Kill Local Development Servers

Close any development server running locally:
- **React/Vue/Next.js**: `npm start`, `npm run dev`, `yarn dev`
- **Express/Node.js**: `node server.js`, `nodemon`
- **Python**: Flask, Django (`python manage.py runserver`)
- **Flutter**: `flutter run`, `flutter serve`
- **Spring Boot/Java**: Any Java application
- **All other local ports**: Any process listening on a TCP port

```bash
./s.sh
# Select which ports to close, or use "all" to close everything
```

### List All Listening Ports
```bash
./s.sh --list | grep -E "Port: [0-9]+"
```

### Check What Would Be Killed
```bash
./s.sh --dry-run
```

### Kill Even Whitelisted Processes
```bash
./s.sh --force  # Use with caution!
```

## ✅ Compatibility

- ✅ macOS (tested on macOS 10.14+)
- ✅ Linux (tested on Ubuntu 18.04+, Fedora 32+)
- ✅ Bash 3+ (works with macOS default bash)
- ✅ Bash 4+
- ✅ Zsh (with some adjustments)

## ⭐ Show Your Support

If this project helped you, please consider giving it a ⭐ on GitHub!

<div align="center">

[![Star History Chart](https://api.star-history.com/svg?repos=badsoulstudio/port-killer&type=Date)](https://star-history.com/#badsoulstudio/port-killer&Date)

</div>

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**BadSoul Studio**

- GitHub: [@badsoulstudio](https://github.com/badsoulstudio)
- Website: [BadSoul Studio](https://github.com/badsoulstudio)

© 2025 BadSoul Studio

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the [contributing guide](CONTRIBUTING.md).

## 📝 Changelog

See the [CHANGELOG.md](CHANGELOG.md) file for version history and updates.

