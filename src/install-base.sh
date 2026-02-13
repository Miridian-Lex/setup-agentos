#!/bin/bash
# Agent OS Base Installation Wrapper
# Idempotent installation with verification

set -e

AGENT_OS_HOME="$HOME/agent-os"
AGENT_OS_REPO="https://github.com/buildermethods/agent-os.git"

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_success() { echo -e "${GREEN}[OK]${NC} $1"; }
print_error() { echo -e "${RED}[FAIL]${NC} $1"; }
print_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_warn() { echo -e "${YELLOW}[WARNING]${NC} $1"; }

check_prerequisites() {
    print_info "Checking prerequisites..."

    if ! command -v git &> /dev/null; then
        print_error "Git not found. Please install git first."
        exit 1
    fi

    print_success "Prerequisites satisfied"
}

check_existing_installation() {
    if [ -d "$AGENT_OS_HOME" ]; then
        print_info "Agent OS already installed at $AGENT_OS_HOME"
        return 0
    fi
    return 1
}

install_base() {
    print_info "Installing Agent OS base..."

    # Clone repository
    print_info "Cloning Agent OS repository..."
    cd "$HOME"
    git clone "$AGENT_OS_REPO" agent-os

    # Remove.git to prevent accidental commits to upstream
    print_info "Removing upstream git linkage..."
    rm -rf "$AGENT_OS_HOME/.git"

    print_success "Base installation complete"
}

verify_installation() {
    print_info "Verifying installation..."

    local errors=0

    # Check directory exists
    if [ ! -d "$AGENT_OS_HOME" ]; then
        print_error "Agent OS directory not found: $AGENT_OS_HOME"
        ((errors++))
    fi

    # Check key directories
    for dir in profiles scripts commands; do
        if [ ! -d "$AGENT_OS_HOME/$dir" ]; then
            print_warn "Missing directory: $dir"
            ((errors++))
        fi
    done

    # Check key files
    if [ ! -f "$AGENT_OS_HOME/config.yml" ]; then
        print_warn "Missing config.yml"
        ((errors++))
    fi

    # Check project install script
    if [ ! -f "$AGENT_OS_HOME/scripts/project-install.sh" ]; then
        print_error "Missing project-install.sh"
        ((errors++))
    fi

    if [ $errors -eq 0 ]; then
        print_success "Installation verified"
        return 0
    else
        print_error "Verification failed with $errors issues"
        return 1
    fi
}

show_next_steps() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Agent OS Base Installation Complete"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "Location: $AGENT_OS_HOME"
    echo ""
    echo "Next steps:"
    echo " 1. Navigate to a project directory"
    echo " 2. Run: $AGENT_OS_HOME/scripts/project-install.sh"
    echo ""
    echo "Or use the wrapper:"
    echo " bash src/install-project.sh"
    echo ""
}

main() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Agent OS Base Installation"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""

    check_prerequisites

    if check_existing_installation; then
        print_warn "Skipping installation (already exists)"

        # Still verify it's intact
        if verify_installation; then
            print_info "Existing installation verified"
            echo ""
            print_info "To reinstall, first remove: rm -rf $AGENT_OS_HOME"
        fi
    else
        install_base

        if verify_installation; then
            show_next_steps
        else
            print_error "Installation completed but verification failed"
            exit 1
        fi
    fi

    echo ""
}

main "$@"
