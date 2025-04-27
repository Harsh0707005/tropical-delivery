#!/bin/bash

# Define variables
BUILD_DIR="build/web"
ZIP_FILE="flutter_web.zip"
SERVER_USER="admintrd"
SERVER_IP="160.153.173.113"
REMOTE_DIR="/var/www/tropicaldelivery.com"
SERVER_PASSWORD="PO#D85#tik!L"

# Build the Flutter web project
echo "Building Flutter web project..."
flutter build web

# Zip the output files - modified to zip contents directly
echo "Zipping files..."
cd $BUILD_DIR && zip -r ../../$ZIP_FILE . && cd ../..

# Upload to the server using sshpass
echo "Uploading to server..."
sshpass -p "$SERVER_PASSWORD" scp $ZIP_FILE $SERVER_USER@$SERVER_IP:$REMOTE_DIR

# SSH into the server, clean up, and deploy
echo "Deploying on server..."
sshpass -p "$SERVER_PASSWORD" ssh -t $SERVER_USER@$SERVER_IP << EOF
    cd $REMOTE_DIR
    # Delete all files and folders except the transferred ZIP file
    find . -mindepth 1 -not -name "$ZIP_FILE" -exec rm -rf {} +
    # Unzip the transferred file
    unzip -o $ZIP_FILE
    # Remove the zip file after extraction
    rm $ZIP_FILE
    echo "Deployment complete!"
EOF

# Cleanup
echo "Cleaning up local files..."
rm $ZIP_FILE