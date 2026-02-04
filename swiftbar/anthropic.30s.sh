#!/bin/bash
# <xbar.title>Anthropic Profile Manager</xbar.title>
# <xbar.version>v1.0</xbar.version>
# <xbar.author>Claude</xbar.author>
# <xbar.author.github>anthropics</xbar.author.github>
# <xbar.desc>Manage Anthropic API profiles from the menu bar</xbar.desc>
# <xbar.dependencies>fish,jq,gum</xbar.dependencies>

CONFIG_FILE="$HOME/.anthropic_profiles.json"
FISH_PATH="/opt/homebrew/bin/fish"
HELPER_SCRIPT="$HOME/SwiftBar/anthropic-helper.sh"

# Check if config file exists
if [ ! -f "$CONFIG_FILE" ]; then
    echo "⚠️ Anthropic"
    echo "---"
    echo "Config file not found | color=red"
    echo "Expected: $CONFIG_FILE | color=gray"
    exit 0
fi

# Check if jq is installed
if ! command -v jq &> /dev/null; then
    echo "⚠️ Anthropic"
    echo "---"
    echo "jq not installed | color=red"
    echo "Install with: brew install jq | color=gray"
    exit 0
fi

# Get current profile
CURRENT=$(jq -r '.current' "$CONFIG_FILE" 2>/dev/null)
if [ -z "$CURRENT" ] || [ "$CURRENT" = "null" ]; then
    echo "⚠️ Anthropic"
    echo "---"
    echo "No active profile | color=red"
else
    echo "🤖 $CURRENT"
fi

echo "---"

# List all profiles with switch option
echo "🔄 Switch Profile"
while IFS= read -r profile; do
    if [ "$profile" = "$CURRENT" ]; then
        echo "-- ★ $profile | color=green terminal=false refresh=true bash='$0' param1=switch param2='$profile'"
    else
        echo "--   $profile | terminal=false refresh=true bash='$0' param1=switch param2='$profile'"
    fi
done < <(jq -r '.profiles | keys[]' "$CONFIG_FILE")

echo "---"

# List all profiles
echo "📋 List All Profiles | terminal=true bash='$HELPER_SCRIPT' param1=list"

# Show profile details
echo "🔍 Show Profile Details"
while IFS= read -r profile; do
    echo "-- $profile | terminal=true bash='$HELPER_SCRIPT' param1=show param2='$profile'"
done < <(jq -r '.profiles | keys[]' "$CONFIG_FILE")

echo "---"

# Add new profile
echo "➕ Add New Profile | terminal=true bash=$FISH_PATH param1=-c param2='anthropic-ui' refresh=true"

# Edit profile
echo "✏️  Edit Profile | terminal=true bash=$FISH_PATH param1=-c param2='anthropic-ui' refresh=true"

# Rename profile
echo "📝 Rename Profile | terminal=true bash=$FISH_PATH param1=-c param2='anthropic-ui' refresh=true"

# Delete profile
echo "🗑️  Delete Profile | terminal=true bash=$FISH_PATH param1=-c param2='anthropic-ui' refresh=true"

echo "---"

# Refresh
echo "🔄 Refresh | refresh=true"

# Open UI
echo "🎨 Open Full UI | terminal=true bash=$FISH_PATH param1=-c param2='anthropic-ui'"

# Handle actions
if [ "$1" = "switch" ]; then
    PROFILE="$2"

    # Check if already current
    if [ "$PROFILE" = "$CURRENT" ]; then
        exit 0
    fi

    # Get profile values
    BASE_URL=$(jq -r ".profiles[\"$PROFILE\"].ANTHROPIC_BASE_URL" "$CONFIG_FILE")
    AUTH_TOKEN=$(jq -r ".profiles[\"$PROFILE\"].ANTHROPIC_AUTH_TOKEN // \"\"" "$CONFIG_FILE")
    API_KEY=$(jq -r ".profiles[\"$PROFILE\"].ANTHROPIC_API_KEY // \"\"" "$CONFIG_FILE")

    # Update config.fish using fish
    $FISH_PATH -c "
        set -l fish_config ~/.config/fish/config.fish

        # Use awk for reliable multi-line replacement
        awk -v profile=\"$PROFILE\" -v url=\"$BASE_URL\" -v token=\"$AUTH_TOKEN\" -v apikey=\"$API_KEY\" '
        BEGIN { in_block = 0 }
        /# BEGIN ANTHROPIC_PROFILE_MANAGER/ {
            print \"# BEGIN ANTHROPIC_PROFILE_MANAGER - DO NOT EDIT MANUALLY\"
            print \"# Managed by anthropic-switch tool - Current profile: \" profile
            print \"set -x ANTHROPIC_BASE_URL \\\"\" url \"\\\"\"
            if (token != \"\") {
                print \"set -x ANTHROPIC_AUTH_TOKEN \\\"\" token \"\\\"\"
            }
            if (apikey != \"\") {
                print \"set -x ANTHROPIC_API_KEY \\\"\" apikey \"\\\"\"
            }
            print \"# END ANTHROPIC_PROFILE_MANAGER\"
            in_block = 1
            next
        }
        /# END ANTHROPIC_PROFILE_MANAGER/ {
            in_block = 0
            next
        }
        !in_block { print }
        ' \$fish_config > \$fish_config.tmp
        mv \$fish_config.tmp \$fish_config

        # Set universal environment variables
        set -Ux ANTHROPIC_BASE_URL \"$BASE_URL\"
        if test -n \"$AUTH_TOKEN\"
            set -Ux ANTHROPIC_AUTH_TOKEN \"$AUTH_TOKEN\"
        else
            set -eU ANTHROPIC_AUTH_TOKEN
            set -e ANTHROPIC_AUTH_TOKEN
        end
        if test -n \"$API_KEY\"
            set -Ux ANTHROPIC_API_KEY \"$API_KEY\"
        else
            set -eU ANTHROPIC_API_KEY
            set -e ANTHROPIC_API_KEY
        end
    "

    # Update current profile
    jq ".current = \"$PROFILE\"" "$CONFIG_FILE" > "$CONFIG_FILE.tmp"
    mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"

    # Show notification
    osascript -e "display notification \"Switched to profile: $PROFILE\" with title \"Anthropic Profile Manager\""
fi
