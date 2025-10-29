# Contributing to PortKiller

Thank you for considering contributing to PortKiller! This document provides guidelines and instructions for contributing.

## Code of Conduct

- Be respectful and inclusive
- Welcome newcomers and help them learn
- Focus on constructive feedback
- Respect different viewpoints and experiences

## How to Contribute

### Reporting Bugs

If you find a bug, please open an issue with:

1. **Clear Title** - Brief summary of the issue
2. **Description** - Detailed explanation of the problem
3. **Steps to Reproduce** - How to trigger the bug
4. **Expected Behavior** - What should happen
5. **Actual Behavior** - What actually happens
6. **Environment** - OS, Bash version, other tools
7. **Log File** - Relevant parts of `~/.process_killer.log`

Example:

```
Title: Whitelist not working on macOS
Description: Custom whitelist patterns are ignored

Steps:
1. Create ~/.ppk_whitelist with "node"
2. Run ./s.sh --list
3. Node processes still shown

Expected: Node processes should be marked as (whitelist)
Actual: Node processes shown without whitelist marker
Environment: macOS 12.0, Bash 3.2
```

### Suggesting Features

Feature requests should include:

1. **Clear Title** - Brief summary of the feature
2. **Problem** - What problem does it solve?
3. **Proposed Solution** - How should it work?
4. **Alternatives** - Other solutions you've considered
5. **Additional Context** - Screenshots, examples, etc.

### Pull Requests

Pull requests are welcome! Please follow these guidelines:

1. **Fork the repository**
2. **Create a feature branch**:
   ```bash
   git checkout -b feature/my-feature
   ```
3. **Make your changes** following the coding standards
4. **Test your changes** thoroughly
5. **Commit with clear messages**:
   ```bash
   git commit -m "Add support for UDP ports"
   ```
6. **Push to your fork**:
   ```bash
   git push origin feature/my-feature
   ```
7. **Open a Pull Request** with a clear description

## Coding Standards

### Bash Style

- Use meaningful variable names
- Comment complex logic
- Follow existing code style
- Keep functions focused and small
- Use local variables in functions

```bash
# Good
local process_count=0
declare -r max_retries=3

# Bad
pc=0
retries=3  # Not a constant
```

### Compatibility

**Critical:** Maintain Bash 3+ compatibility:

```bash
# Good - Bash 3 compatible
declare -a my_array
my_array=(item1 item2 item3)

# Bad - Bash 4+ only
declare -A my_assoc  # Associative arrays not in Bash 3
mapfile my_array      # Not in Bash 3
```

### Error Handling

Always handle errors:

```bash
# Good
if ! command -v tool >/dev/null 2>&1; then
    print_error "Tool not found"
    exit 1
fi

# Bad
tool --help  # May fail
```

### Documentation

- Update README.md for user-facing changes
- Add comments for complex functions
- Update CHANGELOG.md for significant changes
- Keep doc comments in English

### Testing

Test your changes:

```bash
# Test basic functionality
./s.sh --help
./s.sh --list

# Test with real processes
python3 -m http.server 8000 &
./s.sh --list
./s.sh --dry-run
# Kill it
./s.sh

# Test on different OS
# macOS
./s.sh --list

# Linux
./s.sh --list
```

## Development Setup

1. **Clone the repository**:
   ```bash
   git clone https://github.com/yourusername/portkiller.git
   cd portkiller
   ```

2. **Make script executable**:
   ```bash
   chmod +x s.sh
   ```

3. **Test the script**:
   ```bash
   ./s.sh --help
   ./s.sh --list
   ```

4. **Enable debug mode** (for development):
   ```bash
   # Add at the top of s.sh
   set -x  # for debugging
   ```

## Project Structure

```
portkiller/
├── s.sh              # Main script
├── README.md         # User documentation
├── CHANGELOG.md      # Version history
├── INSTALL.md        # Installation guide
├── LICENSE           # MIT License
├── CONTRIBUTING.md   # This file
└── .gitignore        # Git ignore rules
```

## Commit Messages

Write clear, descriptive commit messages:

```
Add support for UDP port filtering

- Added --udp flag to filter UDP ports
- Modified process collection to include UDP
- Updated help text
- Added test cases
```

## Review Process

1. All PRs will be reviewed by maintainers
2. Address feedback and requested changes
3. Ensure all tests pass
4. Maintainer approval required before merge

## Areas for Contribution

### Code
- Bug fixes
- Performance improvements
- New features
- Refactoring

### Documentation
- Improving README
- Adding examples
- Translation (if needed)
- Tutorials

### Testing
- Test cases
- Edge case handling
- Compatibility testing

### User Experience
- Better error messages
- Improved UI/UX
- More informative output
- Better help text

## Quick Contribution Ideas

- [ ] Add support for killing process trees
- [ ] Add export to JSON/CSV
- [ ] Improve error messages
- [ ] Add more example configurations
- [ ] Translate README to other languages
- [ ] Add CI/CD pipelines
- [ ] Performance optimizations
- [ ] Add unit tests

## Questions?

If you have questions about contributing:

1. Check existing issues and PRs
2. Review the code and documentation
3. Open an issue with your question
4. Contact the maintainers

## Recognition

Contributors will be:
- Listed in contributors.md (when created)
- Credited in release notes
- Thanked in project communications

Thank you for contributing to PortKiller! 🎉

