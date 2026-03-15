#!/bin/bash
# submit_to_app_store.sh
# Full pipeline: build archive → export IPA → upload to App Store Connect
# Run from: /Users/dr.alexmitre/Desktop/yoga_fire/

set -e

PROJECT_DIR="/Users/dr.alexmitre/Desktop/yoga_fire"
SCHEME="YogaFire"
ARCHIVE_PATH="$PROJECT_DIR/build/YogaFire.xcarchive"
EXPORT_PATH="$PROJECT_DIR/build/export"
EXPORT_OPTIONS="$PROJECT_DIR/ExportOptions.plist"
ASC="/Users/dr.alexmitre/.local/bin/asc"

echo "=== YogaFire App Store Submission ==="
echo "Project: $PROJECT_DIR"
echo "Scheme: $SCHEME"
echo ""

# Step 1: Check simulator runtimes (needed for actool thinning)
echo "Step 1: Checking simulator runtimes..."
RUNTIME_COUNT=$(xcrun simctl runtime list --json 2>/dev/null | python3 -c "import json,sys; d=json.load(sys.stdin); print(len(d.get('images',[])+d.get('standaloneBundles',[])))" 2>/dev/null || echo "0")
if [ "$RUNTIME_COUNT" = "0" ]; then
    echo "  WARNING: No simulator runtimes installed. Downloading iOS runtime..."
    xcodebuild -downloadPlatform iOS
    echo "  Simulator runtime installation complete."
else
    echo "  OK: $RUNTIME_COUNT simulator runtime(s) available."
fi

# Step 2: Build archive
echo ""
echo "Step 2: Archiving YogaFire..."
mkdir -p "$PROJECT_DIR/build"
xcodebuild archive \
    -project "$PROJECT_DIR/YogaFire.xcodeproj" \
    -scheme "$SCHEME" \
    -archivePath "$ARCHIVE_PATH" \
    -sdk iphoneos \
    -configuration Release \
    -destination "generic/platform=iOS" \
    DEVELOPMENT_TEAM=8UTGJ9D5B6 \
    CODE_SIGN_STYLE=Automatic \
    -allowProvisioningUpdates \
    2>&1 | grep -E "^Build|BUILD|error:|warning:.*error|SUCCEEDED|FAILED|Archive"

if [ ! -d "$ARCHIVE_PATH" ]; then
    echo "ERROR: Archive not created at $ARCHIVE_PATH"
    exit 1
fi
echo "  OK: Archive created at $ARCHIVE_PATH"

# Step 3: Export IPA
echo ""
echo "Step 3: Exporting IPA..."
mkdir -p "$EXPORT_PATH"
xcodebuild -exportArchive \
    -archivePath "$ARCHIVE_PATH" \
    -exportOptionsPlist "$EXPORT_OPTIONS" \
    -exportPath "$EXPORT_PATH" \
    -allowProvisioningUpdates \
    2>&1 | grep -E "^Build|BUILD|error:|SUCCEEDED|FAILED|Export"

IPA_PATH=$(find "$EXPORT_PATH" -name "*.ipa" | head -1)
if [ -z "$IPA_PATH" ]; then
    echo "ERROR: No IPA found in $EXPORT_PATH"
    exit 1
fi
echo "  OK: IPA at $IPA_PATH"

# Step 4: Upload to App Store Connect
echo ""
echo "Step 4: Uploading to App Store Connect..."
xcrun altool --upload-app \
    -f "$IPA_PATH" \
    -t ios \
    --apiKey "$ASC_API_KEY" \
    --apiIssuer "$ASC_ISSUER_ID" \
    --verbose

echo ""
echo "=== Upload complete! ==="
echo "Next steps:"
echo "  1. Create app in App Store Connect (if not done): appstoreconnect.apple.com"
echo "  2. Go to TestFlight tab, find the new build"
echo "  3. Add test information and submit for beta review"
echo "  4. Or go directly to App Store submission"
