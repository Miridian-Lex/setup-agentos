# setup-agentos

Simple, reusable installation and integration utilities for [Agent OS](https://buildermethods.com/agent-os/) - a standards management system for AI-powered development.

## Overview

This project provides wrapper scripts and integration tools to make Agent OS easy to install and manage, with seamless integration into the `lex` launcher system.

## Quick Start

### Install Agent OS Base

```bash
bash src/install-base.sh
```

This installs Agent OS to `~/agent-os/` with all necessary components.

### Enable Agent OS in a Project

```bash
cd /path/to/your/project
bash /path/to/setup-agentos/src/install-project.sh
```

Or with a specific profile:

```bash
bash src/install-project.sh --profile python
```

### Verify Installation

```bash
bash src/verify-install.sh
```

## Scripts

### `src/install-base.sh`

Idempotent base installation of Agent OS to `~/agent-os/`.

**Features:**
- Checks prerequisites (git)
- Clones Agent OS repository
- Removes upstream git linkage
- Verifies installation integrity
- Safe to run multiple times

### `src/install-project.sh`

Installs Agent OS into a specific project.

**Usage:**
```bash
install-project.sh [OPTIONS] [PROJECT_DIR]
```

**Options:**
- `--profile PROFILE` - Use specific profile (e.g., rails, python)
- `--commands-only` - Update only commands, not standards
- `--help` - Show help

### `src/verify-install.sh`

Health check for Agent OS installations.

**Usage:**
```bash
verify-install.sh [OPTIONS] [PROJECT_DIR]
```

**Options:**
- `--base-only` - Check only base installation
- `--project-only` - Check only project installation
- `--help` - Show help

**Checks:**
- Base directory structure
- Required files (config.yml, scripts)
- Project-level installation
- Standards and command files

### `src/lex-integration.sh`

Integration functions for the `lex` launcher.

**Functions:**
- `agentos_base_installed()` - Check if base is installed
- `agentos_project_installed(dir)` - Check project status
- `agentos_install_base()` - Install base
- `agentos_install_project(dir, args...)` - Install in project
- `agentos_verify(args...)` - Run verification
- `agentos_status(dir)` - Show status
- `agentos_update_base()` - Update base installation
- `agentos_init_current_project(profile)` - Initialize in current project

**Can be sourced by lex or run directly:**
```bash
bash src/lex-integration.sh status
bash src/lex-integration.sh init python
```

## Integration with Lex

These scripts are designed to integrate with the `lex` launcher:

**Planned lex commands:**
```bash
lex --agentos-init [project]    # Initialize Agent OS in project
lex --agentos-verify            # Verify installations
lex --agentos-update            # Update base installation
lex --agentos-status            # Show status
```

See the [lex project](../lex/) for integration details.

## Agent OS Features

Once installed in a project, Agent OS provides Claude Code commands:

- `/discover-standards` - Find relevant standards in your codebase
- `/inject-standards` - Apply standards to your context
- `/shape-spec` - Create specification documents
- `/index-standards` - Index standard definitions

## Requirements

- **Bash** 4.0+
- **Git** for cloning Agent OS repository
- **Debian 12** (target system)

## Project Structure

```
setup-agentos/
├── src/
│   ├── install-base.sh       # Base installation wrapper
│   ├── install-project.sh    # Project installation wrapper
│   ├── verify-install.sh     # Installation verification
│   └── lex-integration.sh    # Lex launcher integration
├── tests/
│   └── test-install.sh       # Test suite (planned)
└── docs/
    └── integration-guide.md  # Integration documentation (planned)
```

## References

- **Agent OS Website**: https://buildermethods.com/agent-os/
- **Agent OS GitHub**: https://github.com/buildermethods/agent-os
- **Installation Guide**: https://buildermethods.com/agent-os/installation

## Development

This project is part of the Meridian Lex infrastructure at `~/meridian-home/projects/`.

For development guidance, see `.claude/CLAUDE.md`.

## License

Agent OS is free and open source. This setup utility follows the same licensing.
