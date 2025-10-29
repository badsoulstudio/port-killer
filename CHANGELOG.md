# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2025-01-20

### Added
- Initial public release
- Process discovery using `ss` (Linux) and `lsof` (macOS/Linux)
- Interactive selection with `fzf` (when available)
- Manual selection mode with support for ranges and comma-separated indices
- Comprehensive whitelist system with default and custom patterns
- Safe kill sequence: SIGTERM → SIGINT → SIGKILL
- Detailed process information display:
  - PID and listening port
  - Uptime in human-readable format
  - CPU and memory usage
  - Full command line
  - Working directory
- CLI flags: `--list`, `--dry-run`, `--force`, `--help`
- Comprehensive logging to `~/.process_killer.log`
- Color-coded output with support for `NO_COLOR` environment variable
- Bash 3 compatibility (works on macOS default bash)
- Deduplication of processes (same PID on multiple ports)
- Process ownership check (only kill current user's processes)
- Two-step confirmation before killing processes

### Security
- Only processes owned by current user are displayed
- Whitelist protection for critical services
- Manual confirmation required before any kill operations
- Safe kill sequence with appropriate delays

### Performance
- Fast process discovery using `ss` when available
- Efficient temp file management
- Clean exit handlers with trap cleanup

### Documentation
- Complete README with examples and troubleshooting
- Installation guide (INSTALL.md)
- Contribution guidelines (CONTRIBUTING.md)
- MIT License

## [Unreleased]

### Planned
- Support for UDP ports (optional)
- Kill entire process trees (`killpg`)
- Process filtering by port range
- Export process list to JSON/CSV
- Support for custom kill signals
- Process grouping by command name
- SSH remote port killing (experimental)
- Web UI interface (experimental)

---

### Version History

- **1.1.0** (2025-01-20): Initial release with core functionality

### Notes

- Version numbers follow [Semantic Versioning](https://semver.org/)
- Major version (x.0.0) for incompatible API changes
- Minor version (0.x.0) for backwards-compatible functionality additions
- Patch version (0.0.x) for backwards-compatible bug fixes

