#!/bin/bash
# Script to setup local.properties with signing credentials

LOCAL_PROPS="local.properties"

echo "=================================================="
echo " Setting up local.properties for SliceDS signing   "
echo "=================================================="

# Auto-detect Android SDK if environment variable exists
if [ ! -f "$LOCAL_PROPS" ] || ! grep -q "sdk.dir" "$LOCAL_PROPS"; then
    if [ -n "$ANDROID_HOME" ]; then
        echo "sdk.dir=$ANDROID_HOME" >> "$LOCAL_PROPS"
        echo "Detected Android SDK at: $ANDROID_HOME"
    elif [ -d "$HOME/Library/Android/sdk" ]; then
        echo "sdk.dir=$HOME/Library/Android/sdk" >> "$LOCAL_PROPS"
        echo "Detected Android SDK at: $HOME/Library/Android/sdk"
    else
        echo "Android SDK path could not be auto-detected."
        read -p "Enter Android SDK path (or press Enter to skip): " SDK_PATH
        if [ -n "$SDK_PATH" ]; then
            echo "sdk.dir=$SDK_PATH" >> "$LOCAL_PROPS"
        fi
    fi
fi

# Prompt for keystore credentials
echo ""
echo "Please enter your release keystore configuration:"
read -p "Enter path to your keystore (.jks/.keystore file): " KEYSTORE_PATH
read -s -p "Enter keystore password: " KEYSTORE_PASSWORD
echo ""
read -p "Enter key alias: " KEY_ALIAS
read -s -p "Enter key password: " KEY_PASSWORD
echo ""

if [ -n "$KEYSTORE_PATH" ]; then
    # Resolve absolute path if relative
    if [[ "$KEYSTORE_PATH" != /* ]]; then
        KEYSTORE_PATH="$(pwd)/$KEYSTORE_PATH"
    fi
    echo "" >> "$LOCAL_PROPS"
    echo "# SliceDS Signing Credentials" >> "$LOCAL_PROPS"
    echo "MELONDS_KEYSTORE=$KEYSTORE_PATH" >> "$LOCAL_PROPS"
    echo "MELONDS_KEYSTORE_PASSWORD=$KEYSTORE_PASSWORD" >> "$LOCAL_PROPS"
    echo "MELONDS_KEY_ALIAS=$KEY_ALIAS" >> "$LOCAL_PROPS"
    echo "MELONDS_KEY_PASSWORD=$KEY_PASSWORD" >> "$LOCAL_PROPS"
    echo "--------------------------------------------------"
    echo "Success! Signing credentials appended to $LOCAL_PROPS."
else
    echo "No keystore path provided. Skipping signing setup."
fi
