#!/bin/bash
# Agent OS Project Installation Wrapper
# Installs Agent OS into a specific project with profile support

set -e

AGENT_OS_HOME="$HOME/agent-os"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_success() { echo -e "${GREEN}✓${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}ℹ${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC} $1"; }

usage() {
    echo "Usage: install-project.sh [OPTIONS] [PROJECT_DIR]"
    echo ""
    echo "Options:"
    echo "  --profile PROFILE    Install with specific profile (e.g., rails, python)"
    echo "  --commands-only      Update only commands, not standards"
    echo "  --help              Show this help message"
    echo ""
    echo "If PROJECT_DIR is not specified, uses current directory"
}

check_base_installation() {
    if [ ! -d "$AGENT_OS_HOME" ]; then
        print_error "Agent OS base not found at $AGENT_OS_HOME"
        print_info "Install base first: bash src/install-base.sh"
        exit 1
    fi

    if [ ! -f "$AGENT_OS_HOME/scripts/project-install.sh" ]; then
        print_error "Project install script not found"
        print_info "Base installation may be corrupted"
        exit 1
    fi

    print_success "Base installation found"
}

verify_project_dir() {
    local project_dir="$1"

    if [ ! -d "$project_dir" ]; then
        print_error "Project directory does not exist: $project_dir"
        exit 1
    fi

    # Check if it's a git repository
    if [ ! -d "$project_dir/.git" ]; then
        print_warn "Not a git repository (consider initializing: git init)"
    fi

    print_success "Project directory valid"
}

install_to_project() {
    local project_dir="$1"
    shift
    local args=("$@")

    print_info "Installing Agent OS to: $project_dir"

    cd "$project_dir"

    # Build command
    local cmd="$AGENT_OS_HOME/scripts/project-install.sh"

    # Add arguments
    for arg in "${args[@]}"; do
        cmd="$cmd $arg"
    done

    print_info "Running: $cmd"
    echo ""

    # Execute installation
    bash -c "$cmd"

    echo ""
    print_success "Project installation complete"
}

verify_project_installation() {
    local project_dir="$1"

    print_info "Verifying project installation..."

    local errors=0

    # Check for agent-os directory
    if [ ! -d "$project_dir/agent-os" ]; then
        print_error "agent-os/ directory not created"
        ((errors++))
    fi

    # Check for standards
    if [ ! -d "$project_dir/agent-os/standards" ]; then
        print_warn "standards/ directory not found"
        ((errors++))
    fi

    # Check for Claude Code commands
    if [ ! -d "$project_dir/.claude/commands/agent-os" ]; then
        print_warn ".claude/commands/agent-os/ not found"
        ((errors++))
    fi

    if [ $errors -eq 0 ]; then
        print_success "Project installation verified"
        return 0
    else
        print_warn "Verification found $errors issues (may be expected)"
        return 1
    fi
}

show_available_profiles() {
    if [ -d "$AGENT_OS_HOME/profiles" ]; then
        print_info "Available profiles:"
        ls -1 "$AGENT_OS_HOME/profiles" 2>/dev/null | while read -r profile; do
            echo "  - $profile"
        done
        echo ""
    fi
}

main() {
    local profile=""
    local commands_only=false
    local project_dir="$PWD"
    local args=()

    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --profile)
                profile="$2"
                args+=("--profile" "$2")
                shift 2
                ;;
            --commands-only)
                commands_only=true
                args+=("--commands-only")
                shift
                ;;
            --help|-h)
                usage
                exit 0
                ;;
            *)
                # Assume it's the project directory
                project_dir="$1"
                shift
                ;;
        esac
    done

    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Agent OS Project Installation"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""

    check_base_installation
    verify_project_dir "$project_dir"

    if [ -n "$profile" ]; then
        print_info "Using profile: $profile"
    else
        show_available_profiles
    fi

    echo ""

    install_to_project "$project_dir" "${args[@]}"

    verify_project_installation "$project_dir"

    echo ""
    print_info "Agent OS commands available via Claude Code:"
    echo "  /discover-standards"
    echo "  /inject-standards"
    echo "  /shape-spec"
    echo "  /index-standards"
    echo ""
}

main "$@"
