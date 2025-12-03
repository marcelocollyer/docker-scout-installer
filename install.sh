#!/bin/bash

# Script to install Docker Scout CLI to the latest version
# Automatically detects operating system and architecture

set -e

OWNER="docker"
REPO="scout-cli"
BINARY="docker-scout"
DOCKER_HOME="${HOME}/.docker"
INSTALL_DIR="${DOCKER_HOME}/cli-plugins"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo_info() {
    echo -e "${BLUE}[INFO]${NC} $1" >&2
}

echo_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1" >&2
}

echo_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

# Detect operating system
detect_os() {
    case "$(uname -s)" in
        Linux*)     echo "linux" ;;
        Darwin*)    echo "darwin" ;;
        *)          echo_error "Unsupported operating system: $(uname -s)"; exit 1 ;;
    esac
}

# Detect architecture
detect_arch() {
    case "$(uname -m)" in
        x86_64)     echo "amd64" ;;
        arm64|aarch64) echo "arm64" ;;
        armv7l)    echo "armv7" ;;
        *)          echo_error "Unsupported architecture: $(uname -m)"; exit 1 ;;
    esac
}

# Get latest version from GitHub
get_latest_version() {
    echo_info "Fetching latest Docker Scout CLI version..."
    
    local api_url="https://api.github.com/repos/${OWNER}/${REPO}/releases/latest"
    local latest_tag
    
    if command -v jq &> /dev/null; then
        latest_tag=$(curl -s -- "${api_url}" | jq -r '.tag_name')
    else
        # Fallback without jq
        latest_tag=$(curl -s -- "${api_url}" | grep '"tag_name":' | sed -E 's/.*"([^"]+)".*/\1/')
    fi
    
    if [ -z "$latest_tag" ] || [ "$latest_tag" = "null" ]; then
        echo_error "Failed to fetch latest version"
        exit 1
    fi
    
    echo_success "Latest version found: ${latest_tag}"
    echo "$latest_tag"
}

# Install Docker Scout CLI
install_docker_scout() {
    local VERSION=$1
    local OS=$2
    local ARCH=$3
    
    # Remove 'v' prefix from tag for filename
    VERSION_NUMBER="${VERSION#v}"
    
    # Download URL
    DOWNLOAD_URL="https://github.com/${OWNER}/${REPO}/releases/download/${VERSION}/docker-scout_${VERSION_NUMBER}_${OS}_${ARCH}.tar.gz"
    
    echo_info "Downloading Docker Scout CLI ${VERSION} for ${OS}/${ARCH}..."
    
    # Create temporary directory
    TEMP_DIR=$(mktemp -d)
    trap "rm -rf ${TEMP_DIR}" EXIT
    
    # Download file
    # -L: follow redirects
    # -S: show errors
    # -f: fail silently on HTTP errors (but allow redirects)
    echo_info "Download URL: ${DOWNLOAD_URL}"
    HTTP_CODE=$(curl -sSLo "${TEMP_DIR}/docker-scout.tar.gz" -w "%{http_code}" -- "${DOWNLOAD_URL}")
    
    if [ "$HTTP_CODE" -ne 200 ]; then
        echo_error "Failed to download Docker Scout CLI (HTTP $HTTP_CODE)"
        echo_error "URL: ${DOWNLOAD_URL}"
        echo_error "Please check your internet connection and try again"
        exit 1
    fi
    
    # Verify file was downloaded
    if [ ! -f "${TEMP_DIR}/docker-scout.tar.gz" ] || [ ! -s "${TEMP_DIR}/docker-scout.tar.gz" ]; then
        echo_error "Downloaded file is empty or missing"
        exit 1
    fi
    
    # Extract file
    echo_info "Extracting file..."
    tar -xzf "${TEMP_DIR}/docker-scout.tar.gz" -C "${TEMP_DIR}"
    
    # Create installation directory if it doesn't exist
    mkdir -p "${INSTALL_DIR}"
    
    # Remove previous installation if it exists (but not Docker Desktop symlink)
    if [ -f "${INSTALL_DIR}/${BINARY}" ] && [ ! -L "${INSTALL_DIR}/${BINARY}" ]; then
        echo_info "Removing previous installation..."
        rm -f "${INSTALL_DIR}/${BINARY}"
    fi
    
    # Copy binary
    echo_info "Installing to ${INSTALL_DIR}/${BINARY}..."
    cp "${TEMP_DIR}/${BINARY}" "${INSTALL_DIR}/${BINARY}"
    
    # Make executable
    chmod +x "${INSTALL_DIR}/${BINARY}"
    
    # Remove quarantine attribute on macOS (if necessary)
    if [[ "$OS" == "darwin" ]]; then
        xattr -d com.apple.quarantine "${INSTALL_DIR}/${BINARY}" 2>/dev/null || true
    fi
    
    echo_success "Docker Scout CLI ${VERSION} installed successfully!"
}

# Get currently installed version
get_current_version() {
    local current_version=""
    
    # Try to get version from docker scout command
    if command -v docker &> /dev/null; then
        # Check if docker scout is available
        if docker scout version &>/dev/null; then
            current_version=$(docker scout version 2>/dev/null | grep -oE 'version: v[0-9]+\.[0-9]+\.[0-9]+' | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+' || echo "")
        fi
    fi
    
    # Also check if binary exists in install directory
    if [ -z "$current_version" ] && [ -f "${INSTALL_DIR}/${BINARY}" ]; then
        # Try to get version from the binary directly
        current_version=$("${INSTALL_DIR}/${BINARY}" version 2>/dev/null | grep -oE 'version: v[0-9]+\.[0-9]+\.[0-9]+' | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+' || echo "")
    fi
    
    echo "$current_version"
}

# Main function
main() {
    echo_info "=== Docker Scout CLI Installer ==="
    echo ""
    
    # Detect system
    OS=$(detect_os)
    ARCH=$(detect_arch)
    echo_info "System detected: ${OS}/${ARCH}"
    
    # Check current version
    CURRENT_VERSION=$(get_current_version)
    if [ -n "$CURRENT_VERSION" ]; then
        echo_info "Current version: ${CURRENT_VERSION}"
    else
        echo_info "Docker Scout CLI not found, will install"
    fi
    
    # Get latest version
    LATEST_VERSION=$(get_latest_version)
    
    # Compare versions
    if [ -n "$CURRENT_VERSION" ] && [ "$CURRENT_VERSION" = "$LATEST_VERSION" ]; then
        echo_success "You are already using the latest version: ${LATEST_VERSION}"
        echo_info "No installation needed"
        exit 0
    fi
    
    # Install latest version
    if [ -n "$CURRENT_VERSION" ]; then
        echo_info "Updating from ${CURRENT_VERSION} to ${LATEST_VERSION}"
    fi
    install_docker_scout "$LATEST_VERSION" "$OS" "$ARCH"
    
    # Verify installation
    echo_info "Verifying installation..."
    if [ -f "${INSTALL_DIR}/${BINARY}" ]; then
        "${INSTALL_DIR}/${BINARY}" version
        echo ""
        echo_success "Installation completed! Run 'docker scout version' to verify."
    else
        echo_error "Installation may have failed. Check the file at ${INSTALL_DIR}/${BINARY}"
        exit 1
    fi
}

# Execute the script
main "$@"

