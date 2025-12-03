# Docker Scout CLI Installer

Utility script to install or update Docker Scout CLI to the latest version, automatically detecting the user's operating system and architecture.

## Description

This script installs or updates Docker Scout CLI to the latest version available on GitHub Releases. It automatically detects:
- Operating system (Linux or macOS)
- Architecture (amd64, arm64, armv7)

The binary is installed to `~/.docker/cli-plugins/docker-scout`.

**Smart Installation**: The script checks your current version and only installs if a newer version is available. If you're already on the latest version, it will skip the installation.

## Requirements

- `curl` (usually pre-installed on macOS/Linux)
- `tar` (usually pre-installed on macOS/Linux)
- `jq` (optional, but recommended for more robust JSON parsing)
- `docker` (optional, for version detection)

## Installation

### Direct installation via curl

```bash
curl -sSfL https://raw.githubusercontent.com/marcelocollyer/docker-scout-installer/main/install.sh | sh
```

### Manual installation

```bash
# Clone the repository
git clone https://github.com/marcelocollyer/docker-scout-installer.git
cd docker-scout-installer

# Make the script executable
chmod +x install.sh

# Run the script
./install.sh
```

## Usage

After installation, you can use Docker Scout CLI normally:

```bash
docker scout version
```

To update to the latest version, simply run the installer again:

```bash
./install.sh
```

The script will automatically check if you need an update and only install if a newer version is available.

## How it works

1. Automatically detects operating system and architecture
2. Checks the currently installed version (if any)
3. Fetches the latest version from GitHub Releases
4. Compares versions - if already up-to-date, exits without installing
5. Downloads the binary corresponding to your platform
6. Installs to `~/.docker/cli-plugins/docker-scout`
7. Makes the binary executable
8. Removes quarantine attribute on macOS (if necessary)
9. Verifies the installation

## Features

- ✅ Automatic OS and architecture detection
- ✅ Version checking - skips installation if already up-to-date
- ✅ Safe installation - follows redirects and validates downloads
- ✅ Error handling with informative messages
- ✅ Works with or without Docker Desktop installed

## Example Output

### When update is needed:
```
[INFO] === Docker Scout CLI Installer ===
[INFO] System detected: darwin/arm64
[INFO] Current version: v1.18.3
[INFO] Fetching latest Docker Scout CLI version...
[SUCCESS] Latest version found: v1.18.4
[INFO] Updating from v1.18.3 to v1.18.4
[INFO] Downloading Docker Scout CLI v1.18.4 for darwin/arm64...
[SUCCESS] Docker Scout CLI v1.18.4 installed successfully!
```

### When already up-to-date:
```
[INFO] === Docker Scout CLI Installer ===
[INFO] System detected: darwin/arm64
[INFO] Current version: v1.18.4
[INFO] Fetching latest Docker Scout CLI version...
[SUCCESS] Latest version found: v1.18.4
[SUCCESS] You are already using the latest version: v1.18.4
[INFO] No installation needed
```

## Notes

- Docker Scout CLI also comes installed with Docker Desktop (via symlink)
- This script installs a standalone version that can be updated independently
- The script checks your current version before installing, avoiding unnecessary downloads
- Installation directory: `~/.docker/cli-plugins/docker-scout`

## References

- [Docker Scout CLI Releases](https://github.com/docker/scout-cli/releases)
- [Docker Scout Documentation](https://docs.docker.com/scout/)
