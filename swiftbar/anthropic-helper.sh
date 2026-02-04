#!/bin/bash
# Helper script for Anthropic Profile Manager SwiftBar plugin

CONFIG_FILE="$HOME/.anthropic_profiles.json"
FISH_PATH="/opt/homebrew/bin/fish"

case "$1" in
    "list")
        echo ""
        echo "═══════════════════════════════════════"
        echo "     Anthropic Profile Manager"
        echo "═══════════════════════════════════════"
        echo ""
        echo "All Profiles:"
        echo ""

        CURRENT=$(jq -r '.current' "$CONFIG_FILE")
        jq -r '.profiles | keys[]' "$CONFIG_FILE" | while read -r profile; do
            if [ "$profile" = "$CURRENT" ]; then
                echo "  ★ $profile (current)"
            else
                echo "    $profile"
            fi
        done

        echo ""
        echo "═══════════════════════════════════════"
        echo ""
        read -n 1 -s -r -p "Press any key to continue..."
        ;;

    "show")
        PROFILE="$2"
        echo ""
        echo "═══════════════════════════════════════"
        echo "  Profile: $PROFILE"
        echo "═══════════════════════════════════════"
        echo ""

        echo "ANTHROPIC_BASE_URL:"
        jq -r ".profiles[\"$PROFILE\"].ANTHROPIC_BASE_URL" "$CONFIG_FILE"
        echo ""

        AUTH_TOKEN=$(jq -r ".profiles[\"$PROFILE\"].ANTHROPIC_AUTH_TOKEN // \"\"" "$CONFIG_FILE")
        if [ -n "$AUTH_TOKEN" ]; then
            echo "ANTHROPIC_AUTH_TOKEN:"
            echo "$AUTH_TOKEN"
            echo ""
        fi

        API_KEY=$(jq -r ".profiles[\"$PROFILE\"].ANTHROPIC_API_KEY // \"\"" "$CONFIG_FILE")
        if [ -n "$API_KEY" ]; then
            echo "ANTHROPIC_API_KEY:"
            echo "$API_KEY"
            echo ""
        fi

        echo "═══════════════════════════════════════"
        echo ""
        read -n 1 -s -r -p "Press any key to continue..."
        ;;

    "add")
        $FISH_PATH -c 'anthropic-ui'
        ;;

    "edit")
        $FISH_PATH -c 'anthropic-ui'
        ;;

    "rename")
        $FISH_PATH -c 'anthropic-ui'
        ;;

    "delete")
        $FISH_PATH -c 'anthropic-ui'
        ;;

    *)
        echo "Unknown command: $1"
        exit 1
        ;;
esac
