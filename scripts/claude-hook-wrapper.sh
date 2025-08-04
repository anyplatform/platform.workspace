#!/bin/bash
# Wrapper script to extract message from Claude Code hook JSON and send Pushover notification

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

# Read JSON from stdin
HOOK_INPUT=$(cat)

# Extract the hook event name
HOOK_EVENT=$(echo "$HOOK_INPUT" | jq -r '.hook_event_name // empty')

# Determine message based on event type
case "$HOOK_EVENT" in
    "Stop")
        # For Stop events, extract the transcript and get the last assistant message
        TRANSCRIPT_PATH=$(echo "$HOOK_INPUT" | jq -r '.transcript_path // empty')
        if [ -n "$TRANSCRIPT_PATH" ] && [ -f "$TRANSCRIPT_PATH" ]; then
            # JSONL format: Get the last assistant message from the transcript
            MESSAGE=$(grep '"type":"assistant"' "$TRANSCRIPT_PATH" | tail -1 | jq -r '.message.content[0].text // empty' 2>/dev/null | head -c 1000)
            # If no message found, use default
            if [ -z "$MESSAGE" ] || [ "$MESSAGE" = "null" ]; then
                MESSAGE="Task completed"
            fi
        else
            MESSAGE="Task completed"
        fi
        TITLE="Task Completed"
        PRIORITY="0"
        SOUND="cosmic"
        ;;
    "UserPromptSubmit")
        # For user prompts, use the prompt text
        MESSAGE=$(echo "$HOOK_INPUT" | jq -r '.prompt // "New prompt submitted"' | head -c 1000)
        TITLE="Claude Code - User Input"
        PRIORITY="0"
        SOUND="pushover"
        ;;
    "Notification")
        # For notifications, use a simple message
        MESSAGE="Claude needs your attention"
        TITLE="Claude Code - Help Needed"
        PRIORITY="1"
        SOUND="persistent"
        ;;
    *)
        # Default message
        MESSAGE="Event: ${HOOK_EVENT:-Unknown}"
        TITLE="Claude Code"
        PRIORITY="0"
        SOUND="pushover"
        ;;
esac

# Call the pushover notification script
"$SCRIPT_DIR/pushover-notify.sh" "$TITLE" "$MESSAGE" "$PRIORITY" "$SOUND"