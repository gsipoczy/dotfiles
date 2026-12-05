#!/usr/bin/env bash
set -e

PROJECT_DIR=$(find /workspaces -maxdepth 1 -mindepth 1 -not -name ".*" | head -n 1)

if [ -n "$PROJECT_DIR" ]; then
    cd "$PROJECT_DIR"
fi

echo "--- Checking project type in $(pwd) ---"

# 1. Check for Rust project
if [ -f "Cargo.toml" ] || [ -n "$(find . -maxdepth 2 -name "Cargo.toml" 2>/dev/null)" ]; then
    echo "--- Rust project detected: Installing Rust ---"
    if ! command -v rustc &> /dev/null; then
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
        source "$HOME/.cargo/env"
    fi
    for i in {1..15}; do
        if command -v code &> /dev/null; then
            code --install-extension rust-lang.rust-analyzer --force
            break
        fi
        sleep 2
    done
else
    echo "No Cargo.toml found, skipping Rust."
fi

# 2. Check for Python / Jupyter project
if [ -f "requirements.txt" ] || [ -f "pyproject.toml" ] || [ -n "$(find . -maxdepth 2 \( -name "*.py" -o -name "*.ipynb" \) 2>/dev/null)" ]; then
    echo "--- Python project detected: Setting up .venv & Jupyter ---"
    if [ ! -d ".venv" ]; then
        python3 -m venv .venv
    fi

    source .venv/bin/activate
    pip install --upgrade pip
    pip install ipykernel

    if [ -f "requirements.txt" ]; then
        echo "Installing requirements.txt..."
        pip install -r requirements.txt
    fi

    for i in {1..15}; do
        if command -v code &> /dev/null; then
            code --install-extension ms-python.python --force
            code --install-extension ms-toolsai.jupyter --force
            break
        fi
        sleep 2
    done
else
    echo "No Python files found, skipping Python setup."
fi

# Fix iPadOS hardware keyboard focus in VS Code editor
mkdir -p "$HOME/.vscode-remote/data/Machine"
python3 -c 'import json, os; p=os.path.expanduser("~/.vscode-remote/data/Machine/settings.json"); d=json.load(open(p)) if os.path.exists(p) else {}; d["editor.editContext"]="off"; json.dump(d, open(p,"w"), indent=2)'

echo "--- Smart Setup Complete! ---"
