#!/bin/bash

# Telegram Human-in-the-Loop Skill Installer for Claude Code
# Usage: ./install.sh [--project | --path <path>]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_NAME="telegram-human-loop"
SOURCE_DIR="$SCRIPT_DIR/skill"
CONFIG_FILE="$HOME/.claude/telegram.json"

# Default to personal installation
INSTALL_PATH="$HOME/.claude/skills/$SKILL_NAME"
RUN_SETUP=false

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --project)
            INSTALL_PATH=".claude/skills/$SKILL_NAME"
            shift
            ;;
        --path)
            INSTALL_PATH="$2"
            shift 2
            ;;
        --setup)
            RUN_SETUP=true
            shift
            ;;
        -h|--help)
            echo "Telegram Human-in-the-Loop Skill Installer"
            echo ""
            echo "Usage: ./install.sh [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --project     Install to current project (.claude/skills/$SKILL_NAME)"
            echo "  --path PATH   Install to custom path"
            echo "  --setup       Configure Telegram bot token and chat ID"
            echo "  -h, --help    Show this help message"
            echo ""
            echo "Default: Install to ~/.claude/skills/$SKILL_NAME"
            echo "Credentials are stored in $CONFIG_FILE"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

# Check if source directory exists
if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: Source directory '$SOURCE_DIR' not found"
    exit 1
fi

# Check if SKILL.md exists
if [ ! -f "$SOURCE_DIR/SKILL.md" ]; then
    echo "Error: SKILL.md not found in '$SOURCE_DIR'"
    exit 1
fi

# Create parent directory if needed
mkdir -p "$(dirname "$INSTALL_PATH")"

# Check if destination already exists
if [ -d "$INSTALL_PATH" ]; then
    echo "Warning: '$INSTALL_PATH' already exists"
    read -p "Overwrite? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Installation cancelled"
        exit 0
    fi
    rm -rf "$INSTALL_PATH"
fi

# Copy skill files
echo "Installing Telegram Human-in-the-Loop Skill..."
cp -r "$SOURCE_DIR" "$INSTALL_PATH"

echo ""
echo "Successfully installed to: $INSTALL_PATH"
echo ""
echo "Installed files:"
find "$INSTALL_PATH" -type f -name "*.md" | while read -r file; do
    echo "  - $(basename "$file")"
done
echo ""
echo "The skill is now available in Claude Code."

# --- Credential setup ---
# Run setup if --setup was passed OR if config file doesn't exist yet
if [ "$RUN_SETUP" = true ] || [ ! -f "$CONFIG_FILE" ]; then
    echo ""
    echo "=== Telegram Credential Setup ==="
    echo "Credentials will be saved to: $CONFIG_FILE"
    echo ""

    EXISTING_TOKEN=""
    EXISTING_CHAT_ID=""

    # Load existing values if config already exists
    if [ -f "$CONFIG_FILE" ]; then
        EXISTING_TOKEN=$(grep -o '"bot_token"[[:space:]]*:[[:space:]]*"[^"]*"' "$CONFIG_FILE" | sed 's/.*: *"//;s/"//' 2>/dev/null || true)
        EXISTING_CHAT_ID=$(grep -o '"chat_id"[[:space:]]*:[[:space:]]*"[^"]*"' "$CONFIG_FILE" | sed 's/.*: *"//;s/"//' 2>/dev/null || true)
    fi

    # Prompt for bot token
    if [ -n "$EXISTING_TOKEN" ]; then
        MASKED="${EXISTING_TOKEN:0:8}...${EXISTING_TOKEN: -4}"
        echo "Current bot token: $MASKED"
        read -p "Enter new bot token (or press Enter to keep current): " BOT_TOKEN
        [ -z "$BOT_TOKEN" ] && BOT_TOKEN="$EXISTING_TOKEN"
    else
        read -p "Enter your Telegram bot token (from @BotFather): " BOT_TOKEN
    fi

    # Prompt for chat ID
    if [ -n "$EXISTING_CHAT_ID" ]; then
        echo "Current chat ID: $EXISTING_CHAT_ID"
        read -p "Enter new chat ID (or press Enter to keep current): " CHAT_ID
        [ -z "$CHAT_ID" ] && CHAT_ID="$EXISTING_CHAT_ID"
    else
        read -p "Enter your Telegram chat ID: " CHAT_ID
    fi

    if [ -n "$BOT_TOKEN" ] && [ -n "$CHAT_ID" ]; then
        mkdir -p "$HOME/.claude"
        cat > "$CONFIG_FILE" << EOF
{
  "bot_token": "$BOT_TOKEN",
  "chat_id": "$CHAT_ID"
}
EOF
        chmod 600 "$CONFIG_FILE"
        echo ""
        echo "Credentials saved to $CONFIG_FILE (permissions: 600)"
    else
        echo ""
        echo "Skipped — missing bot token or chat ID."
        echo "Run './install.sh --setup' later to configure."
    fi
fi

echo ""
echo "Try saying 'ask me on Telegram if we should proceed' to activate it!"