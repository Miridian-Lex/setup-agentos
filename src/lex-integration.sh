#!/bin/bash
# Lex Integration for Agent OS
# Functions and commands for integrating Agent OS into lex launcher

set -e

# Source this file from lex or call functions directly
SETUP_AGENTOS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && cd .. && pwd)"
AGENT_OS_HOME="$HOME/agent-os"

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_success() { echo -e "${GREEN}✓${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}ℹ${NC} $1"; }

# Check if Agent OS base is installed
agentos_base_installed() {
    [ -d "$AGENT_OS_HOME" ] && [ -f "$AGENT_OS_HOME/scripts/project-install.sh" ]
}

# Check if Agent OS is installed in a project
agentos_project_installed() {
    local project_dir="$1"
    [ -d "$project_dir/agent-os" ] && [ -d "$project_dir/.claude/commands/agent-os" ]
}

# Install Agent OS base
agentos_install_base() {
    echo ""
    print_info "Installing Agent OS base..."
    bash "$SETUP_AGENTOS_DIR/src/install-base.sh"
}

# Install Agent OS in a project
agentos_install_project() {
    local project_dir="$1"
    shift
    local args=("$@")

    if [ ! -d "$project_dir" ]; then
        print_error "Project directory not found: $project_dir"
        return 1
    fi

    echo ""
    print_info "Installing Agent OS in project: $project_dir"
    bash "$SETUP_AGENTOS_DIR/src/install-project.sh" "$project_dir" "${args[@]}"
}

# Verify Agent OS installations
agentos_verify() {
    bash "$SETUP_AGENTOS_DIR/src/verify-install.sh" "$@"
}

# Show Agent OS status for a project
agentos_status() {
    local project_dir="${1:-.}"

    echo ""
    echo "Agent OS Status"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # Base installation
    if agentos_base_installed; then
        echo -e "Base:    ${GREEN}Installed${NC} ($AGENT_OS_HOME)"
    else
        echo -e "Base:    ${RED}Not Installed${NC}"
        echo ""
        print_info "Install with: lex --agentos-install-base"
        echo ""
        return 1
    fi

    # Project installation
    if [ -d "$project_dir" ]; then
        if agentos_project_installed "$project_dir"; then
            echo -e "Project: ${GREEN}Enabled${NC} ($project_dir)"

            # Count standards
            if [ -d "$project_dir/agent-os/standards" ]; then
                local count=$(find "$project_dir/agent-os/standards" -type f -name "*.md" 2>/dev/null | wc -l)
                echo "Standards: $count files"
            fi
        else
            echo -e "Project: ${YELLOW}Not Enabled${NC}"
            echo ""
            print_info "Enable with: lex --agentos-init"
        fi
    fi

    echo ""
}

# Update Agent OS base installation
agentos_update_base() {
    if ! agentos_base_installed; then
        print_error "Agent OS base not installed"
        print_info "Install first: lex --agentos-install-base"
        return 1
    fi

    echo ""
    print_info "Updating Agent OS base..."
    print_warn "This will replace the current installation"
    echo ""
    read -p "Continue? (y/n): " confirm

    if [[ "$confirm" == "y" ]]; then
        print_info "Backing up current installation..."
        mv "$AGENT_OS_HOME" "$AGENT_OS_HOME.backup-$(date +%Y%m%d-%H%M%S)"

        agentos_install_base

        print_success "Update complete"
        print_info "Old installation backed up"
    else
        print_info "Update cancelled"
    fi

    echo ""
}

# Initialize Agent OS in current project (called from lex context)
agentos_init_current_project() {
    local project_dir="$PWD"
    local profile="${1:-}"

    if agentos_project_installed "$project_dir"; then
        print_info "Agent OS already installed in this project"
        agentos_status "$project_dir"
        return 0
    fi

    if ! agentos_base_installed; then
        print_error "Agent OS base not installed"
        print_info "Install base first: lex --agentos-install-base"
        return 1
    fi

    local args=()
    if [ -n "$profile" ]; then
        args+=("--profile" "$profile")
    fi

    agentos_install_project "$project_dir" "${args[@]}"
}

# Command-line interface (if run directly)
if [ "${BASH_SOURCE[0]}" == "${0}" ]; then
    case "${1:-help}" in
        status)
            agentos_status "${2:-.}"
            ;;
        install-base)
            agentos_install_base
            ;;
        install-project)
            shift
            agentos_install_project "$@"
            ;;
        verify)
            shift
            agentos_verify "$@"
            ;;
        update-base)
            agentos_update_base
            ;;
        init)
            agentos_init_current_project "$2"
            ;;
        *)
            echo "Usage: lex-integration.sh <command> [args]"
            echo ""
            echo "Commands:"
            echo "  status [dir]              Show Agent OS status"
            echo "  install-base              Install Agent OS base"
            echo "  install-project <dir>     Install Agent OS in project"
            echo "  verify [dir]              Verify installations"
            echo "  update-base               Update Agent OS base"
            echo "  init [profile]            Initialize in current project"
            ;;
    esac
fi
