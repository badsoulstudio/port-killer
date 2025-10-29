# Installation Guide

This guide will help you install and set up PortKiller on your system.

## Requirements

Before installing, ensure you have:

- **Bash 3+** (macOS default is Bash 3, most Linux systems have Bash 4+)
- **lsof** - Available on macOS by default, install on Linux if needed
- **Core Unix tools**: `ps`, `awk`, `grep` (usually pre-installed)

Optional but recommended:
- **fzf** - For interactive fuzzy selection (much better UX)

## Installation Methods

### Method 1: Direct Download (Recommended)

1. Download the script:

```bash
curl -O https://raw.githubusercontent.com/yourusername/portkiller/main/s.sh
```

Or if you have the repository cloned:

```bash
git clone https://github.com/yourusername/portkiller.git
cd portkiller
```

2. Make the script executable:

```bash
chmod +x s.sh
```

3. (Optional) Move to a directory in your PATH for global access:

```bash
sudo mv s.sh /usr/local/bin/ppk
```

Now you can run it from anywhere:

```bash
ppk
```

### Method 2: From Source

If you have the source code:

```bash
cd portkiller
chmod +x s.sh
./s.sh --help
```

## Installing Dependencies

### macOS

All dependencies are pre-installed. Optional enhancement:

```bash
# Install fzf for better UX
brew install fzf
```

### Linux (Ubuntu/Debian)

Install `lsof` if not already present:

```bash
sudo apt-get update
sudo apt-get install lsof
```

Optional `fzf`:

```bash
# Option 1: From apt
sudo apt-get install fzf

# Option 2: From GitHub (latest version)
git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
~/.fzf/install
```

### Linux (Fedora/RHEL/CentOS)

Install `lsof`:

```bash
sudo dnf install lsof
```

Optional `fzf`:

```bash
sudo dnf install fzf
```

### Linux (Arch)

Install from AUR:

```bash
yay -S lsof fzf
```

## Post-Installation Setup

### 1. Create Custom Whitelist (Optional)

Create a whitelist file to protect your custom processes:

```bash
nano ~/.ppk_whitelist
```

Add patterns (one per line, regex supported):

```
# My development servers
node
python.*django
# My API servers
gunicorn
uvicorn
```

### 2. Test Installation

Run the script to verify everything works:

```bash
./s.sh --help
```

You should see the help message.

### 3. Test Process Listing

List all your listening TCP ports:

```bash
./s.sh --list
```

You should see a list of processes (or an empty list if none are running).

### 4. Test Dry Run

See what would be killed without actually killing anything:

```bash
./s.sh --dry-run
```

## Installation Verification

To verify your installation, run these checks:

```bash
# Check script is executable
ls -la s.sh

# Check dependencies
which lsof
which ps
which awk
which grep

# Check optional fzf
which fzf || echo "fzf not installed (optional)"

# Test script
./s.sh --help

# Test logging
./s.sh --list
cat ~/.process_killer.log
```

## Troubleshooting Installation

### "Permission denied"

Make the script executable:

```bash
chmod +x s.sh
```

### "Missing required tools"

Install missing tools:

```bash
# macOS
brew install lsof

# Ubuntu/Debian
sudo apt-get install lsof

# Fedora
sudo dnf install lsof
```

### "Command not found"

If you moved the script to a custom location, ensure it's in your PATH or use the full path:

```bash
# Check if in PATH
which ppk

# Use full path if not in PATH
/path/to/s.sh
```

### "Script runs but shows no processes"

This is normal if no processes are listening on TCP ports:

1. Start a test server to verify:
```bash
python3 -m http.server 8000 &
./s.sh --list
```

2. You should see the Python server in the list.

3. Kill it:
```bash
./s.sh
# Select the process and confirm
```

## PATH Setup (Optional)

To use the script from anywhere without the full path:

### Option 1: Add to PATH

1. Add to your shell configuration file:

```bash
# For bash
echo 'export PATH="$PATH:/path/to/portkiller"' >> ~/.bashrc

# For zsh
echo 'export PATH="$PATH:/path/to/portkiller"' >> ~/.zshrc
```

2. Create a symlink or alias:

```bash
# Create symlink in /usr/local/bin
sudo ln -s /path/to/portkiller/s.sh /usr/local/bin/ppk

# Or create an alias
echo 'alias ppk="/path/to/portkiller/s.sh"' >> ~/.bashrc
source ~/.bashrc
```

### Option 2: Install as System Command

```bash
sudo cp s.sh /usr/local/bin/ppk
sudo chmod +x /usr/local/bin/ppk

# Now use from anywhere
ppk --help
```

## Updating

To update to the latest version:

```bash
# If you cloned the repo
cd portkiller
git pull

# If you downloaded directly
curl -O https://raw.githubusercontent.com/yourusername/portkiller/main/s.sh
chmod +x s.sh
```

## Uninstallation

To remove PortKiller:

1. Remove the script:
```bash
rm /usr/local/bin/ppk  # if you moved it
# or
rm /path/to/s.sh
```

2. (Optional) Remove whitelist:
```bash
rm ~/.ppk_whitelist
```

3. (Optional) Remove log file:
```bash
rm ~/.process_killer.log
```

## Next Steps

- Read [README.md](README.md) for usage instructions
- Check [CONTRIBUTING.md](CONTRIBUTING.md) if you want to contribute
- See [CHANGELOG.md](CHANGELOG.md) for version history

## Getting Help

If you encounter issues:

1. Check the [README.md](README.md) troubleshooting section
2. Review the log file: `~/.process_killer.log`
3. Run with `--help` flag: `./s.sh --help`
4. Open an issue on GitHub (if applicable)

## Support

For questions, bug reports, or feature requests, please open an issue on GitHub or contact the maintainers.

