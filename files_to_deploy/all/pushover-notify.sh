#!/bin/bash
# Bash script for Pushover notifications on macOS

# Default values
TITLE="${1:-Claude Code}"
MESSAGE="${2:-Task completed}"
PRIORITY="${3:-0}"
SOUND="${4:-pushover}"

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

# Load values directly from .env file
if [ -f "$SCRIPT_DIR/.env" ]; then
    PUSHOVER_USER=$(grep '^PUSHOVER_USER=' "$SCRIPT_DIR/.env" | cut -d'=' -f2-)
    PUSHOVER_API=$(grep '^PUSHOVER_API=' "$SCRIPT_DIR/.env" | cut -d'=' -f2-)
else
    echo "Error: .env file not found at $SCRIPT_DIR/.env" >&2
    exit 1
fi

# Check if credentials exist
if [ -z "$PUSHOVER_USER" ]; then
    echo "Error: PUSHOVER_USER not found in .env file" >&2
    exit 1
fi

if [ -z "$PUSHOVER_API" ]; then
    echo "Error: PUSHOVER_API not found in .env file" >&2
    exit 1
fi

# Send notification using curl
response=$(curl -s -X POST https://api.pushover.net/1/messages.json \
    -d "token=$PUSHOVER_API" \
    -d "user=$PUSHOVER_USER" \
    -d "title=$TITLE" \
    -d "message=$MESSAGE" \
    -d "priority=$PRIORITY" \
    -d "sound=$SOUND")

# Check if successful
if echo "$response" | grep -q '"status":1'; then
    echo "Notification sent successfully"
else
    echo "Failed to send notification: $response" >&2
    exit 1
fi