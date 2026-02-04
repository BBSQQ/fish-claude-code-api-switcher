function anthropic-switch --description "Switch between Anthropic API profiles"
    set -l config_file ~/.anthropic_profiles.json

    # Check if config file exists
    if not test -f $config_file
        echo "Error: Config file not found at $config_file"
        return 1
    end

    # Check if jq is installed
    if not command -v jq >/dev/null 2>&1
        echo "Error: jq is required but not installed."
        echo "Install it with: brew install jq"
        return 1
    end

    # If no argument, show current profile
    if test (count $argv) -eq 0
        set -l current (jq -r '.current' $config_file)
        echo "Current profile: $current"
        echo ""
        echo "ANTHROPIC_BASE_URL: $ANTHROPIC_BASE_URL"
        if set -q ANTHROPIC_AUTH_TOKEN
            echo "ANTHROPIC_AUTH_TOKEN: "(string sub -l 20 $ANTHROPIC_AUTH_TOKEN)"..."
        end
        if set -q ANTHROPIC_API_KEY
            echo "ANTHROPIC_API_KEY: "(string sub -l 20 $ANTHROPIC_API_KEY)"..."
        end
        echo ""
        echo "Usage:"
        echo "  anthropic-switch <profile>              Switch to profile"
        echo "  anthropic-switch list                   List all profiles"
        echo "  anthropic-switch show <profile>         Show profile details"
        echo "  anthropic-switch add <profile>          Add new profile"
        echo "  anthropic-switch edit <profile>         Edit existing profile"
        echo "  anthropic-switch rename <old> <new>     Rename profile"
        echo "  anthropic-switch delete <profile>       Delete profile"
        return 0
    end

    # List all profiles
    if test "$argv[1]" = "list"
        set -l current (jq -r '.current' $config_file)
        echo "Available profiles:"
        for profile in (jq -r '.profiles | keys[]' $config_file)
            if test "$profile" = "$current"
                echo "  * $profile (current)"
            else
                echo "    $profile"
            end
        end
        return 0
    end

    # Show profile details
    if test "$argv[1]" = "show"
        if test (count $argv) -lt 2
            echo "Error: Please specify a profile name"
            echo "Usage: anthropic-switch show <profile>"
            return 1
        end
        set -l profile_name $argv[2]
        set -l profile_exists (jq -r ".profiles | has(\"$profile_name\")" $config_file)
        if test "$profile_exists" != "true"
            echo "Error: Profile '$profile_name' not found"
            return 1
        end
        echo "Profile: $profile_name"
        echo "ANTHROPIC_BASE_URL: "(jq -r ".profiles[\"$profile_name\"].ANTHROPIC_BASE_URL" $config_file)
        set -l auth_token (jq -r ".profiles[\"$profile_name\"].ANTHROPIC_AUTH_TOKEN // \"\"" $config_file)
        if test -n "$auth_token"
            echo "ANTHROPIC_AUTH_TOKEN: $auth_token"
        end
        set -l api_key (jq -r ".profiles[\"$profile_name\"].ANTHROPIC_API_KEY // \"\"" $config_file)
        if test -n "$api_key"
            echo "ANTHROPIC_API_KEY: $api_key"
        end
        return 0
    end

    # Add new profile
    if test "$argv[1]" = "add"
        if test (count $argv) -lt 2
            echo "Error: Please specify a profile name"
            echo "Usage: anthropic-switch add <profile>"
            return 1
        end
        set -l profile_name $argv[2]
        set -l profile_exists (jq -r ".profiles | has(\"$profile_name\")" $config_file)
        if test "$profile_exists" = "true"
            echo "Error: Profile '$profile_name' already exists"
            echo "Use 'anthropic-switch edit $profile_name' to modify it"
            return 1
        end
        echo "Adding new profile: $profile_name"
        read -P "ANTHROPIC_BASE_URL: " base_url
        read -P "ANTHROPIC_AUTH_TOKEN (optional, press Enter to skip): " auth_token
        read -P "ANTHROPIC_API_KEY (optional, press Enter to skip): " api_key
        if test -z "$auth_token" -a -z "$api_key"
            echo "Error: At least one of ANTHROPIC_AUTH_TOKEN or ANTHROPIC_API_KEY is required"
            return 1
        end
        jq --arg url "$base_url" --arg token "$auth_token" --arg key "$api_key" \
            '.profiles[$name] = {ANTHROPIC_BASE_URL: $url} + (if $token != "" then {ANTHROPIC_AUTH_TOKEN: $token} else {} end) + (if $key != "" then {ANTHROPIC_API_KEY: $key} else {} end)' \
            --arg name "$profile_name" $config_file > $config_file.tmp
        and mv $config_file.tmp $config_file
        echo "✓ Profile '$profile_name' added successfully"
        return 0
    end

    # Edit existing profile
    if test "$argv[1]" = "edit"
        if test (count $argv) -lt 2
            echo "Error: Please specify a profile name"
            echo "Usage: anthropic-switch edit <profile>"
            return 1
        end
        set -l profile_name $argv[2]
        set -l profile_exists (jq -r ".profiles | has(\"$profile_name\")" $config_file)
        if test "$profile_exists" != "true"
            echo "Error: Profile '$profile_name' not found"
            return 1
        end
        echo "Editing profile: $profile_name"
        set -l old_base_url (jq -r ".profiles[\"$profile_name\"].ANTHROPIC_BASE_URL" $config_file)
        set -l old_auth_token (jq -r ".profiles[\"$profile_name\"].ANTHROPIC_AUTH_TOKEN // \"\"" $config_file)
        set -l old_api_key (jq -r ".profiles[\"$profile_name\"].ANTHROPIC_API_KEY // \"\"" $config_file)

        echo "Current ANTHROPIC_BASE_URL: $old_base_url"
        read -P "New ANTHROPIC_BASE_URL (press Enter to keep): " base_url
        if test -z "$base_url"
            set base_url $old_base_url
        end

        if test -n "$old_auth_token"
            echo "Current ANTHROPIC_AUTH_TOKEN: "(string sub -l 20 $old_auth_token)"..."
        else
            echo "Current ANTHROPIC_AUTH_TOKEN: (not set)"
        end
        read -P "New ANTHROPIC_AUTH_TOKEN (press Enter to keep): " auth_token
        if test -z "$auth_token"
            set auth_token $old_auth_token
        end

        if test -n "$old_api_key"
            echo "Current ANTHROPIC_API_KEY: "(string sub -l 20 $old_api_key)"..."
        else
            echo "Current ANTHROPIC_API_KEY: (not set)"
        end
        read -P "New ANTHROPIC_API_KEY (press Enter to keep): " api_key
        if test -z "$api_key"
            set api_key $old_api_key
        end

        if test -z "$auth_token" -a -z "$api_key"
            echo "Error: At least one of ANTHROPIC_AUTH_TOKEN or ANTHROPIC_API_KEY is required"
            return 1
        end

        jq --arg url "$base_url" --arg token "$auth_token" --arg key "$api_key" \
            '.profiles[$name] = {ANTHROPIC_BASE_URL: $url} + (if $token != "" then {ANTHROPIC_AUTH_TOKEN: $token} else {} end) + (if $key != "" then {ANTHROPIC_API_KEY: $key} else {} end)' \
            --arg name "$profile_name" $config_file > $config_file.tmp
        and mv $config_file.tmp $config_file
        echo "✓ Profile '$profile_name' updated successfully"
        return 0
    end

    # Delete profile
    if test "$argv[1]" = "delete"
        if test (count $argv) -lt 2
            echo "Error: Please specify a profile name"
            echo "Usage: anthropic-switch delete <profile>"
            return 1
        end
        set -l profile_name $argv[2]
        set -l profile_exists (jq -r ".profiles | has(\"$profile_name\")" $config_file)
        if test "$profile_exists" != "true"
            echo "Error: Profile '$profile_name' not found"
            return 1
        end
        set -l current (jq -r '.current' $config_file)
        if test "$profile_name" = "$current"
            echo "Error: Cannot delete the currently active profile"
            echo "Switch to another profile first"
            return 1
        end
        read -P "Delete profile '$profile_name'? (y/N): " confirm
        if test "$confirm" = "y" -o "$confirm" = "Y"
            jq "del(.profiles[\"$profile_name\"])" $config_file > $config_file.tmp
            mv $config_file.tmp $config_file
            echo "✓ Profile '$profile_name' deleted successfully"
        else
            echo "Cancelled"
        end
        return 0
    end

    # Rename profile
    if test "$argv[1]" = "rename"
        if test (count $argv) -lt 3
            echo "Error: Please specify old and new profile names"
            echo "Usage: anthropic-switch rename <old-name> <new-name>"
            return 1
        end
        set -l old_name $argv[2]
        set -l new_name $argv[3]

        # Check if old profile exists
        set -l old_exists (jq -r ".profiles | has(\"$old_name\")" $config_file)
        if test "$old_exists" != "true"
            echo "Error: Profile '$old_name' not found"
            return 1
        end

        # Check if new name already exists
        set -l new_exists (jq -r ".profiles | has(\"$new_name\")" $config_file)
        if test "$new_exists" = "true"
            echo "Error: Profile '$new_name' already exists"
            return 1
        end

        # Add new profile with old data and delete old profile
        jq ".profiles[\"$new_name\"] = .profiles[\"$old_name\"] | del(.profiles[\"$old_name\"])" $config_file > $config_file.tmp
        mv $config_file.tmp $config_file

        # Update current if needed
        set -l current (jq -r '.current' $config_file)
        if test "$old_name" = "$current"
            jq ".current = \"$new_name\"" $config_file > $config_file.tmp
            mv $config_file.tmp $config_file
        end

        echo "✓ Profile renamed from '$old_name' to '$new_name'"
        return 0
    end

    # Switch to specified profile
    set -l profile_name $argv[1]

    # Check if profile exists
    set -l profile_exists (jq -r ".profiles | has(\"$profile_name\")" $config_file)
    if test "$profile_exists" != "true"
        echo "Error: Profile '$profile_name' not found"
        echo "Run 'anthropic-switch list' to see available profiles"
        return 1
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

    # Update current profile in config
    jq ".current = \"$profile_name\"" $config_file > $config_file.tmp
    mv $config_file.tmp $config_file

    echo "✓ Switched to profile: $profile_name"
    echo "  ANTHROPIC_BASE_URL: $base_url"
    if test -n "$auth_token"
        echo "  ANTHROPIC_AUTH_TOKEN: "(string sub -l 20 $auth_token)"..."
    end
    if test -n "$api_key"
        echo "  ANTHROPIC_API_KEY: "(string sub -l 20 $api_key)"..."
    end
end
