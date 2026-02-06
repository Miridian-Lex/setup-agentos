#!/bin/bash
# Agent OS Installation Verification
# Health check for base and project installations

set -e

AGENT_OS_HOME="$HOME/agent-os"

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_success() { echo -e "${GREEN}✓${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}ℹ${NC} $1"; }
print_warn() { echo -e "${YELLOW}⚠${NC} $1"; }

check_base() {
    echo "Checking Base Installation:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    local errors=0

    # Base directory
    if [ -d "$AGENT_OS_HOME" ]; then
        print_success "Base directory exists: $AGENT_OS_HOME"
    else
        print_error "Base directory not found: $AGENT_OS_HOME"
        ((errors++))
    fi

    # Key directories
    for dir in profiles scripts commands; do
        if [ -d "$AGENT_OS_HOME/$dir" ]; then
            print_success "$dir/ directory present"
        else
            print_error "$dir/ directory missing"
            ((errors++))
        fi
    done

    # Config file
    if [ -f "$AGENT_OS_HOME/config.yml" ]; then
        print_success "config.yml present"
    else
        print_warn "config.yml missing"
        ((errors++))
    fi

    # Project install script
    if [ -f "$AGENT_OS_HOME/scripts/project-install.sh" ]; then
        print_success "project-install.sh present"

        # Check if executable
        if [ -x "$AGENT_OS_HOME/scripts/project-install.sh" ]; then
            print_success "project-install.sh is executable"
        else
            print_warn "project-install.sh not executable"
        fi
    else
        print_error "project-install.sh missing"
        ((errors++))
    fi

    echo ""
    return $errors
}

check_project() {
    local project_dir="${1:-.}"

    echo "Checking Project Installation: $project_dir"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    local errors=0

    # Project agent-os directory
    if [ -d "$project_dir/agent-os" ]; then
        print_success "Project agent-os/ directory present"
    else
        print_error "Project agent-os/ directory not found"
        print_info "Run: bash src/install-project.sh"
        ((errors++))
        echo ""
        return $errors
    fi

    # Standards directory
    if [ -d "$project_dir/agent-os/standards" ]; then
        print_success "standards/ directory present"

        # Count standards
        local count=$(find "$project_dir/agent-os/standards" -type f -name "*.md" 2>/dev/null | wc -l)
        print_info "Standards files: $count"
    else
        print_warn "standards/ directory not found"
        ((errors++))
    fi

    # Index file
    if [ -f "$project_dir/agent-os/standards/index.yml" ]; then
        print_success "standards/index.yml present"
    else
        print_warn "standards/index.yml missing"
    fi

    # Claude Code commands
    if [ -d "$project_dir/.claude/commands/agent-os" ]; then
        print_success ".claude/commands/agent-os/ present"

        # Count command files
        local cmd_count=$(find "$project_dir/.claude/commands/agent-os" -type f -name "*.md" 2>/dev/null | wc -l)
        print_info "Command files: $cmd_count"
    else
        print_warn ".claude/commands/agent-os/ not found"
        ((errors++))
    fi

    echo ""
    return $errors
}

show_summary() {
    local base_status=$1
    local project_status=$2
    local project_checked=$3

    echo "Summary:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    if [ $base_status -eq 0 ]; then
        echo -e "Base Installation:    ${GREEN}HEALTHY${NC}"
    else
        echo -e "Base Installation:    ${RED}ISSUES FOUND${NC} ($base_status)"
    fi

    if [ "$project_checked" = true ]; then
        if [ $project_status -eq 0 ]; then
            echo -e "Project Installation: ${GREEN}HEALTHY${NC}"
        else
            echo -e "Project Installation: ${YELLOW}ISSUES FOUND${NC} ($project_status)"
        fi
    else
        echo "Project Installation: NOT CHECKED"
    fi

    echo ""

    local total=$((base_status + project_status))
    if [ $total -eq 0 ] && [ "$project_checked" = true ]; then
        print_success "All checks passed"
    elif [ $total -eq 0 ]; then
        print_info "Base installation verified"
    else
        print_warn "Some issues found - review output above"
    fi

    echo ""
}

usage() {
    echo "Usage: verify-install.sh [OPTIONS] [PROJECT_DIR]"
    echo ""
    echo "Options:"
    echo "  --base-only         Check only base installation"
    echo "  --project-only      Check only project installation"
    echo "  --help              Show this help message"
    echo ""
    echo "If PROJECT_DIR is not specified, uses current directory"
}

main() {
    local check_base=true
    local check_project=true
    local project_dir="$PWD"

    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --base-only)
                check_project=false
                shift
                ;;
            --project-only)
                check_base=false
                shift
                ;;
            --help|-h)
                usage
                exit 0
                ;;
            *)
                project_dir="$1"
                shift
                ;;
        esac
    done

    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Agent OS Installation Verification"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""

    local base_status=0
    local project_status=0

    if [ "$check_base" = true ]; then
        check_base
        base_status=$?
    fi

    if [ "$check_project" = true ]; then
        check_project "$project_dir"
        project_status=$?
    fi

    show_summary $base_status $project_status "$check_project"
}

main "$@"
