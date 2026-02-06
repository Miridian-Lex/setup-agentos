# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**setup-agentos** provides simple, reusable installation and integration utilities for [Agent OS](https://buildermethods.com/agent-os/) - a standards management system for AI-powered development.

**Mission:** Enable easy Agent OS deployment and integrate it seamlessly with the `lex` launcher system, allowing one-command enablement on any project.

**Reference:** [Agent OS GitHub](https://github.com/buildermethods/agent-os) | [Installation Guide](https://buildermethods.com/agent-os/installation)

## Project Structure

```
setup-agentos/
├── src/
│   ├── install-base.sh       # Base Agent OS installation wrapper
│   ├── install-project.sh    # Project Agent OS installation wrapper
│   ├── lex-integration.sh    # Integration with lex launcher
│   └── verify-install.sh     # Installation verification
├── tests/
│   └── test-install.sh       # Installation test suite
└── docs/
    └── integration-guide.md  # Lex integration documentation
```

## Planned Features

### 1. Wrapper Scripts (`src/`)
- **install-base.sh**: Idempotent base installation with verification
- **install-project.sh**: Project-level installation with profile support
- **verify-install.sh**: Health checks for Agent OS installation
- **lex-integration.sh**: Hooks for `lex` command integration

### 2. Lex Integration
Enable Agent OS on projects via:
```bash
lex --agentos-init [project-name]  # Initialize Agent OS in project
lex project-name                    # Auto-detect and activate if installed
```

### 3. Project Templates
- Default profiles for common stacks (Python, Node.js, Mixed)
- Quick-start standards for new projects
- Integration with `lex --new` workflow

## Agent OS Architecture

Agent OS uses a two-part installation structure:

### Base Installation (`~/agent-os/`)
Centralized in home directory, contains:
- `profiles/` - Reusable standards sets
- `scripts/` - Installation and sync scripts
- `commands/` - Slash commands for projects
- `config.yml` - Configuration settings

**Installation:**
```bash
cd ~
git clone https://github.com/buildermethods/agent-os.git && rm -rf ~/agent-os/.git
```

### Project Installation (`project/agent-os/`)
Project-specific standards and specs:
- `agent-os/standards/` - Project coding standards
- `agent-os/standards/index.yml` - Standard matching index
- `.claude/commands/agent-os/` - Claude Code slash commands

**Installation:**
```bash
~/agent-os/scripts/project-install.sh [--profile PROFILE] [--commands-only]
```

### Available Agent OS Commands (via Claude Code)
- `/discover-standards` - Find relevant standards
- `/inject-standards` - Apply standards to project
- `/shape-spec` - Create specification documents
- `/index-standards` - Index standard definitions

## Development Guidelines

### Script Development
- **Python scripts**: Place in `src/`, follow PEP 8
- **Bash scripts**: Use `#!/bin/bash` shebang, include error handling (`set -e`)
- **Node.js/TypeScript**: Use ES modules, include package.json if needed
- **Mixed tooling**: Keep each utility self-contained when possible

### Installation Scripts
When creating installation/setup scripts:
- Check for prerequisites before proceeding
- Provide clear error messages for missing dependencies
- Support both fresh installs and updates
- Include dry-run/preview options where appropriate
- Handle permissions correctly (sudo when needed, but minimize)
- Test on clean Debian 12 environment (target system)

### Credentials and Secrets
ALWAYS check `~/.config/secrets.yaml` before requesting credentials:
- Contains OS passwords, API keys, database credentials
- Required for automated installation steps
- File permissions must be `600`

### Testing
- Test all scripts in isolated environment before committing
- Verify idempotency (safe to run multiple times)
- Check error handling paths
- Document required system state/prerequisites

## Development Roadmap

### Phase 1: Core Installation Scripts
1. Create `install-base.sh` wrapper
2. Create `install-project.sh` wrapper
3. Add verification and health checks
4. Test on clean Debian 12 system

### Phase 2: Lex Integration
1. Design `lex` command integration hooks
2. Add `--agentos-init` flag support
3. Create auto-detection for project launch
4. Document integration patterns

### Phase 3: Templates and Profiles
1. Define default profile templates
2. Create quick-start standards
3. Integrate with `lex --new` workflow
4. Add profile selection during init

## Common Operations

### Running Installation Scripts
```bash
# Base installation (idempotent)
bash src/install-base.sh

# Project installation
cd /path/to/project
bash /path/to/setup-agentos/src/install-project.sh

# Verify installation
bash src/verify-install.sh
```

### Testing
```bash
# Run installation tests
bash tests/test-install.sh

# Test on isolated environment
# (uses scratchpad or temp directory)
```

### Development Workflow
1. Modify scripts in `src/`
2. Test locally with verification
3. Run test suite
4. Commit with conventional commits
5. Test on clean system before release

### Installation Target
These utilities are intended for Debian 12 systems with:
- Python 3.11.2
- Node.js v20.20.0 LTS (if needed)
- Java OpenJDK 17 (if needed)
- Standard POSIX shell utilities

## Integration with Meridian Lex Infrastructure

This project is part of the Meridian Lex operational environment:
- **Home Base**: `~/meridian-home/`
- **Launcher**: `lex` command at `~/.local/bin/lex`
- **Projects Root**: `~/meridian-home/projects/`

### Lex Integration Points

**Configuration** (`~/meridian-home/LEX-CONFIG.yaml`):
```yaml
agent_os:
  enabled: true
  auto_init_new_projects: true  # Initialize Agent OS on `lex --new`
  default_profile: "mixed"       # Default profile for new projects
  base_path: "~/agent-os"
```

**Project Metadata** (`~/meridian-home/PROJECT-MAP.md`):
- Track which projects have Agent OS enabled
- Link related projects with shared standards
- Document project-specific profiles

**State Tracking** (`~/meridian-home/STATE.md`):
- Log Agent OS installation status
- Track base installation version
- Monitor project-level installations

### Lex Command Extensions

Planned `lex` commands for Agent OS:
```bash
lex --agentos-init [project]    # Initialize Agent OS in project
lex --agentos-verify            # Verify Agent OS installations
lex --agentos-update            # Update base Agent OS
lex --agentos-profile [profile] # Set project profile
```

## Style Conventions

- **Bash**: Use `snake_case` for functions and variables
- **Python**: Follow PEP 8, use `snake_case`
- **Node.js/TypeScript**: Use `camelCase` for variables/functions, `PascalCase` for classes
- **Documentation**: Use clear, imperative language ("Install dependencies", not "Installing dependencies")
- **Error messages**: Include context and suggested remediation

## Git Workflow

- Commit messages: Use conventional commits format
- Co-authored commits: Include `Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>`
- Keep commits atomic and focused
- Test before committing
