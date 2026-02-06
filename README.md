# telegram-bot-skill

A Claude Code skill that lets AI agents ask human-in-the-loop questions via a Telegram bot. Use it to request approvals, collect missing details, or send status updates when the user is away from the keyboard.

## Features

- 💬 **Ask for Approval**: Send a clear question and wait for a reply
- 🧭 **Gather Missing Info**: Request specifics needed to continue a task
- 📲 **Status Updates**: Push progress notifications to the user
- ✅ **Quick Replies**: Offer inline buttons for common responses

## Installation

### Prerequisites

- Claude Code installed and configured
- Bash shell (macOS/Linux)
- A Telegram bot token (create one via [@BotFather](https://t.me/BotFather))
- Your Telegram `chat_id` (message your bot, then call `getUpdates` to find it)

### Quick Install

Install to your personal Claude Code skills directory:

```bash
./install.sh
```

### Project Installation

Install to the current project's `.claude/skills` directory:

```bash
./install.sh --project
```

### Custom Path

Install to a custom location:

```bash
./install.sh --path /path/to/custom/location
```

### Credential Setup

The installer saves your bot token and chat ID to `~/.claude/telegram.json` so they persist across all Claude Code sessions.

Run setup during install:

```bash
./install.sh --setup
```

Or run setup separately at any time:

```bash
./install.sh --setup
```

If the config file doesn't exist when you first install, the installer will prompt you automatically.

### Getting Your `chat_id`

1. Create a bot with [@BotFather](https://t.me/BotFather) and copy the token.
1. Send any message to your new bot in Telegram.
1. Call the Telegram API to retrieve the chat ID:
   `curl -s "https://api.telegram.org/bot<YOUR_TOKEN>/getUpdates" | jq '.result[0].message.chat.id'`
1. Provide both values when the installer prompts you (they'll be saved to `~/.claude/telegram.json`).

## Usage

Once installed, the skill will automatically trigger when users ask to:

- Ask for confirmation or approval
- Request missing details
- Send a status update via Telegram
- Wait for a reply while the agent continues

### Example Queries

- "Ask me on Telegram if we should proceed with the deployment"
- "Ping me for approval once the report is ready"
- "Send a status update to my phone every 30 minutes"
- "Ask me which region to use and wait for my reply"

## How It Works

No webhooks or ngrok required — the skill uses **polling** (`getUpdates`) so Claude Code only makes outbound HTTP requests.

```text
Claude Code                     Telegram API                   User (phone)
    |                                |                              |
    |-- POST sendMessage ----------->|                              |
    |                                |------ push notification ---->|
    |                                |                              |
    |   (wait / do other work)       |                              |
    |                                |                              |
    |                                |<-------- user replies -------|
    |-- GET getUpdates ------------->|                              |
    |<---- reply text ---------------|                              |
    |                                |                              |
    |   (continue with answer)       |                              |
```

## API Overview

### Base URL

```text
https://api.telegram.org
```

### Authentication

Telegram uses a bot token in the URL path:

```text
/bot{TELEGRAM_BOT_TOKEN}/METHOD
```

### Available Endpoints

1. **Send Message** - `POST /bot{token}/sendMessage`
   - Ask questions, send status updates, or provide summaries
   - Optional inline keyboard for quick replies

2. **Get Updates** - `GET /bot{token}/getUpdates`
   - Poll for replies when the user responds
   - Track `update_id` to avoid duplicates

For detailed API documentation, see [skill/SKILL.md](skill/SKILL.md).

## Credential File

Credentials live at `~/.claude/telegram.json` with mode `600`:

```json
{
  "bot_token": "123456:ABC-DEF...",
  "chat_id": "987654321"
}
```

The agent reads this file automatically before every Telegram API call. If the file is missing, the agent will ask you for the values and create it.

## Requirements

- Telegram bot token (from [@BotFather](https://t.me/BotFather))
- Telegram `chat_id` for the user or group

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For issues, questions, or contributions, please refer to the Telegram Bot API documentation or contact support.
