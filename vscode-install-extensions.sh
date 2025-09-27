#!/bin/bash
set -eu

USERNAME=node

USER_HOME=$(getent passwd "$USERNAME" | cut -d: -f6)

# Find the VS Code server bin directory
VSCODE_BIN_DIR="$(find "${USER_HOME}/.vscode-server" -type d -name "bin" | head -n1 || true)"

if [[ -z "$VSCODE_BIN_DIR" ]]; then
    echo "VS Code Server not found yet. Connect once via Remote-SSH so it installs, then re-run."
    echo "Expected path: ${USER_HOME}/.vscode-server/bin/"
    exit 1
fi

# Ensure correct ownership of VS Code server directory
sudo chown -R "$USERNAME:$USERNAME" "${USER_HOME}/.vscode-server"

# Ensure extensions directory has proper permissions
sudo chmod 755 "${USER_HOME}/.vscode-server/extensions"

# Try different possible binary names
CODE_CLI=""
for bin_name in "code" "code-server"; do
    if [[ -x "${VSCODE_BIN_DIR}/${bin_name}" ]]; then
        CODE_CLI="${VSCODE_BIN_DIR}/${bin_name}"
        break
    fi
done

if [[ -z "$CODE_CLI" ]]; then
    echo "VS Code CLI binary not found in ${VSCODE_BIN_DIR}/"
    echo "Available files:"
    ls -la "${VSCODE_BIN_DIR}/" 2>/dev/null || echo "Directory not found"
    exit 1
fi

EXTS=(
    "hediet.vscode-drawio"
    "streetsidesoftware.code-spell-checker"
    "ms-vscode-remote.remote-containers"
    "ms-azuretools.vscode-docker"
    "ms-vscode.remote-server"
    "EditorConfig.EditorConfig"
    "dbaeumer.vscode-eslint"
    "GitHub.copilot"
    "GitHub.copilot-chat"
    "Orta.vscode-jest"
    "ZainChen.json"
    "PKief.material-icon-theme"
    "esbenp.prettier-vscode"
    "rvest.vs-code-prettier-eslint"
    "foxundermoon.shell-format"
    "zeithaste.cursorCharCode"
    "redhat.vscode-xml"
    "shd101wyy.markdown-preview-enhanced"
    "DavidAnson.vscode-markdownlint"
    "ms-vscode.vscode-speech"
    "ms-vscode.vscode-speech-language-pack-ru-ru"
    "ms-vscode.vscode-speech-language-pack-en-gb"
    "christian-kohler.path-intellisense"
)

echo "Using VS Code Server CLI: $CODE_CLI"
echo "Installing extensions..."

for ext in "${EXTS[@]}"; do
    echo "Installing $ext..."
    if [[ "$ext" == "redhat.vscode-xml" ]]; then
        rm -rf "${USER_HOME}/.vscode-server/extensions/redhat.vscode-xml*"
    fi
    if "$CODE_CLI" --install-extension "$ext" --force; then
        echo " Successfully installed $ext"
    else
        echo " Failed to install $ext"
    fi
done

echo "Extension installation completed."
