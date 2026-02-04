function anthropic-ui --description "Visual interface for managing Anthropic API profiles"
    set -l config_file ~/.anthropic_profiles.json

    # Check if config file exists
    if not test -f $config_file
        gum style --foreground 196 "Error: Config file not found at $config_file"
        return 1
    end

    # Check if gum and jq are installed
    if not command -v gum >/dev/null 2>&1
        echo "Error: gum is required but not installed."
        echo "Install it with: brew install gum"
        return 1
    end
    if not command -v jq >/dev/null 2>&1
        echo "Error: jq is required but not installed."
        echo "Install it with: brew install jq"
        return 1
    end

    while true
        # Show header
        gum style \
            --foreground 212 --border-foreground 212 --border double \
            --align center --width 50 --margin "1 2" --padding "1 2" \
            'Anthropic API Profile Manager'

        # Get current profile
        set -l current (jq -r '.current' $config_file)
        gum style --foreground 86 "Current Profile: $current"
        echo ""

        # Main menu
        set -l choice (gum choose \
            "Switch Profile" \
            "List All Profiles" \
            "Add New Profile" \
            "Edit Profile" \
            "Rename Profile" \
            "Delete Profile" \
            "Show Profile Details" \
            "Exit")

        switch $choice
            case "Switch Profile"
                clear
                gum style --foreground 212 "Select a profile to switch to:"
                gum style --foreground 240 "(★ indicates current profile)"
                echo ""

                # Get current profile
                set -l current (jq -r '.current' $config_file)

                # Build profile list with current marker
                set -l profile_list
                for profile in (jq -r '.profiles | keys[]' $config_file)
                    if test "$profile" = "$current"
                        set -a profile_list "★ $profile"
                    else
                        set -a profile_list "  $profile"
                    end
                end

                set -l selected (gum choose $profile_list)

                if test -n "$selected"
                    # Remove marker and trim spaces to get actual profile name
                    set -l profile_name (string trim (string replace -r '^[★ ]+' '' $selected))

                    # Check if already current
                    if test "$profile_name" = "$current"
                        gum style --foreground 240 "Already using profile: $profile_name"
                        sleep 1
                        clear
                        continue
                    end

                    # Get profile values
                    set -l base_url (jq -r ".profiles[\"$profile_name\"].ANTHROPIC_BASE_URL" $config_file)
                    set -l auth_token (jq -r ".profiles[\"$profile_name\"].ANTHROPIC_AUTH_TOKEN // \"\"" $config_file)
                    set -l api_key (jq -r ".profiles[\"$profile_name\"].ANTHROPIC_API_KEY // \"\"" $config_file)

                    # Update config.fish
                    set -l fish_config ~/.config/fish/config.fish

                    # Use awk for reliable multi-line replacement
                    awk -v profile="$profile_name" -v url="$base_url" -v token="$auth_token" -v apikey="$api_key" '
                    BEGIN { in_block = 0 }
                    /# BEGIN ANTHROPIC_PROFILE_MANAGER/ {
                        print "# BEGIN ANTHROPIC_PROFILE_MANAGER - DO NOT EDIT MANUALLY"
                        print "# Managed by anthropic-switch tool - Current profile: " profile
                        print "set -x ANTHROPIC_BASE_URL \"" url "\""
                        if (token != "") {
                            print "set -x ANTHROPIC_AUTH_TOKEN \"" token "\""
                        }
                        if (apikey != "") {
                            print "set -x ANTHROPIC_API_KEY \"" apikey "\""
                        }
                        print "# END ANTHROPIC_PROFILE_MANAGER"
                        in_block = 1
                        next
                    }
                    /# END ANTHROPIC_PROFILE_MANAGER/ {
                        in_block = 0
                        next
                    }
                    !in_block { print }
                    ' $fish_config > $fish_config.tmp
                    mv $fish_config.tmp $fish_config

                    # Set universal environment variables (effective in all fish shells)
                    set -Ux ANTHROPIC_BASE_URL $base_url
                    if test -n "$auth_token"
                        set -Ux ANTHROPIC_AUTH_TOKEN $auth_token
                    else
                        set -eU ANTHROPIC_AUTH_TOKEN
                        set -e ANTHROPIC_AUTH_TOKEN
                    end
                    if test -n "$api_key"
                        set -Ux ANTHROPIC_API_KEY $api_key
                    else
                        set -eU ANTHROPIC_API_KEY
                        set -e ANTHROPIC_API_KEY
                    end

                    # Update current profile
                    jq ".current = \"$profile_name\"" $config_file > $config_file.tmp
                    mv $config_file.tmp $config_file

                    gum style --foreground 86 "✓ Switched to profile: $profile_name"
                    sleep 1
                end
                clear

            case "List All Profiles"
                clear
                gum style --foreground 212 "All Profiles:"
                echo ""

                set -l current (jq -r '.current' $config_file)
                for profile in (jq -r '.profiles | keys[]' $config_file)
                    if test "$profile" = "$current"
                        gum style --foreground 86 "  ★ $profile (current)"
                    else
                        echo "    $profile"
                    end
                end

                echo ""
                gum style --foreground 240 "Press any key to continue..."
                read -n 1
                clear

            case "Add New Profile"
                clear
                gum style --foreground 212 "Add New Profile"
                echo ""

                set -l profile_name (gum input --placeholder "Profile name")
                if test -z "$profile_name"
                    gum style --foreground 196 "Profile name cannot be empty"
                    sleep 1
                    clear
                    continue
                end

                # Check if profile exists
                set -l profile_exists (jq -r ".profiles | has(\"$profile_name\")" $config_file)
                if test "$profile_exists" = "true"
                    gum style --foreground 196 "Error: Profile '$profile_name' already exists"
                    sleep 2
                    clear
                    continue
                end

                set -l base_url (gum input --placeholder "ANTHROPIC_BASE_URL")
                set -l auth_token (gum input --placeholder "ANTHROPIC_AUTH_TOKEN (optional)" --password)
                set -l api_key (gum input --placeholder "ANTHROPIC_API_KEY (optional)" --password)

                if test -z "$auth_token" -a -z "$api_key"
                    gum style --foreground 196 "Error: At least one of ANTHROPIC_AUTH_TOKEN or ANTHROPIC_API_KEY is required"
                    sleep 2
                    clear
                    continue
                end

                # Add profile
                jq --arg url "$base_url" --arg token "$auth_token" --arg key "$api_key" \
                    '.profiles[$name] = {ANTHROPIC_BASE_URL: $url} + (if $token != "" then {ANTHROPIC_AUTH_TOKEN: $token} else {} end) + (if $key != "" then {ANTHROPIC_API_KEY: $key} else {} end)' \
                    --arg name "$profile_name" $config_file > $config_file.tmp
                and mv $config_file.tmp $config_file

                gum style --foreground 86 "✓ Profile '$profile_name' added successfully"
                sleep 1
                clear

            case "Edit Profile"
                clear
                gum style --foreground 212 "Select a profile to edit:"
                echo ""

                set -l profiles (jq -r '.profiles | keys[]' $config_file)
                set -l selected (gum choose $profiles)

                if test -n "$selected"
                    clear
                    gum style --foreground 212 "Editing profile: $selected"
                    echo ""

                    set -l old_base_url (jq -r ".profiles[\"$selected\"].ANTHROPIC_BASE_URL" $config_file)
                    set -l old_auth_token (jq -r ".profiles[\"$selected\"].ANTHROPIC_AUTH_TOKEN // \"\"" $config_file)
                    set -l old_api_key (jq -r ".profiles[\"$selected\"].ANTHROPIC_API_KEY // \"\"" $config_file)

                    gum style --foreground 240 "Current ANTHROPIC_BASE_URL: $old_base_url"
                    set -l base_url (gum input --placeholder "New ANTHROPIC_BASE_URL (leave empty to keep)" --value "$old_base_url")
                    if test -z "$base_url"
                        set base_url $old_base_url
                    end

                    if test -n "$old_auth_token"
                        gum style --foreground 240 "Current ANTHROPIC_AUTH_TOKEN: "(string sub -l 20 $old_auth_token)"..."
                    else
                        gum style --foreground 240 "Current ANTHROPIC_AUTH_TOKEN: (not set)"
                    end
                    set -l auth_token (gum input --placeholder "New ANTHROPIC_AUTH_TOKEN (leave empty to keep)" --password)
                    if test -z "$auth_token"
                        set auth_token $old_auth_token
                    end

                    if test -n "$old_api_key"
                        gum style --foreground 240 "Current ANTHROPIC_API_KEY: "(string sub -l 20 $old_api_key)"..."
                    else
                        gum style --foreground 240 "Current ANTHROPIC_API_KEY: (not set)"
                    end
                    set -l api_key (gum input --placeholder "New ANTHROPIC_API_KEY (leave empty to keep)" --password)
                    if test -z "$api_key"
                        set api_key $old_api_key
                    end

                    if test -z "$auth_token" -a -z "$api_key"
                        gum style --foreground 196 "Error: At least one of ANTHROPIC_AUTH_TOKEN or ANTHROPIC_API_KEY is required"
                        sleep 2
                        clear
                        continue
                    end

                    jq --arg url "$base_url" --arg token "$auth_token" --arg key "$api_key" \
                        '.profiles[$name] = {ANTHROPIC_BASE_URL: $url} + (if $token != "" then {ANTHROPIC_AUTH_TOKEN: $token} else {} end) + (if $key != "" then {ANTHROPIC_API_KEY: $key} else {} end)' \
                        --arg name "$selected" $config_file > $config_file.tmp
                    and mv $config_file.tmp $config_file

                    gum style --foreground 86 "✓ Profile '$selected' updated successfully"
                    sleep 1
                end
                clear

            case "Rename Profile"
                clear
                gum style --foreground 212 "Select a profile to rename:"
                echo ""

                set -l profiles (jq -r '.profiles | keys[]' $config_file)
                set -l selected (gum choose $profiles)

                if test -n "$selected"
                    clear
                    gum style --foreground 212 "Renaming profile: $selected"
                    echo ""

                    set -l new_name (gum input --placeholder "Enter new profile name")

                    if test -z "$new_name"
                        gum style --foreground 196 "Profile name cannot be empty"
                        sleep 1
                        clear
                        continue
                    end

                    # Check if new name already exists
                    set -l new_exists (jq -r ".profiles | has(\"$new_name\")" $config_file)
                    if test "$new_exists" = "true"
                        gum style --foreground 196 "Error: Profile '$new_name' already exists"
                        sleep 2
                        clear
                        continue
                    end

                    # Rename profile
                    jq ".profiles[\"$new_name\"] = .profiles[\"$selected\"] | del(.profiles[\"$selected\"])" $config_file > $config_file.tmp
                    mv $config_file.tmp $config_file

                    # Update current if needed
                    set -l current (jq -r '.current' $config_file)
                    if test "$selected" = "$current"
                        jq ".current = \"$new_name\"" $config_file > $config_file.tmp
                        mv $config_file.tmp $config_file
                    end

                    gum style --foreground 86 "✓ Profile renamed from '$selected' to '$new_name'"
                    sleep 1
                end
                clear

            case "Delete Profile"
                clear
                gum style --foreground 212 "Select a profile to delete:"
                echo ""

                set -l profiles (jq -r '.profiles | keys[]' $config_file)
                set -l selected (gum choose $profiles)

                if test -n "$selected"
                    set -l current (jq -r '.current' $config_file)
                    if test "$selected" = "$current"
                        gum style --foreground 196 "Error: Cannot delete the currently active profile"
                        gum style --foreground 240 "Switch to another profile first"
                        sleep 2
                        clear
                        continue
                    end

                    gum confirm "Delete profile '$selected'?" && begin
                        jq "del(.profiles[\"$selected\"])" $config_file > $config_file.tmp
                        mv $config_file.tmp $config_file
                        gum style --foreground 86 "✓ Profile '$selected' deleted successfully"
                        sleep 1
                    end
                end
                clear

            case "Show Profile Details"
                clear
                gum style --foreground 212 "Select a profile to view:"
                echo ""

                set -l profiles (jq -r '.profiles | keys[]' $config_file)
                set -l selected (gum choose $profiles)

                if test -n "$selected"
                    clear
                    gum style \
                        --foreground 212 --border-foreground 212 --border rounded \
                        --padding "1 2" --margin "1 0" \
                        "Profile: $selected"

                    set -l base_url (jq -r ".profiles[\"$selected\"].ANTHROPIC_BASE_URL" $config_file)
                    set -l auth_token (jq -r ".profiles[\"$selected\"].ANTHROPIC_AUTH_TOKEN // \"\"" $config_file)
                    set -l api_key (jq -r ".profiles[\"$selected\"].ANTHROPIC_API_KEY // \"\"" $config_file)

                    echo ""
                    gum style --foreground 86 "ANTHROPIC_BASE_URL:"
                    echo "  $base_url"
                    echo ""
                    if test -n "$auth_token"
                        gum style --foreground 86 "ANTHROPIC_AUTH_TOKEN:"
                        echo "  $auth_token"
                        echo ""
                    end
                    if test -n "$api_key"
                        gum style --foreground 86 "ANTHROPIC_API_KEY:"
                        echo "  $api_key"
                        echo ""
                    end

                    gum style --foreground 240 "Press any key to continue..."
                    read -n 1
                end
                clear

            case "Exit"
                gum style --foreground 86 "Goodbye!"
                return 0
        end
    end
end
