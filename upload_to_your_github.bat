@echo off
title Upload Flex & Glow App to Your GitHub
color 0A

echo ================================================
echo Uploading Flex & Glow App to Your GitHub Account
echo ================================================
echo.

echo Current directory:
cd
echo.

echo Step 1: Initializing Git repository...
git init
if %errorlevel% neq 0 (
    echo ❌ Error initializing Git repository
    echo Please make sure Git is installed on your system
    pause
    exit /b %errorlevel%
)
echo ✅ Git repository initialized
echo.

echo Step 2: Adding all files...
git add .
if %errorlevel% neq 0 (
    echo ❌ Error adding files
    pause
    exit /b %errorlevel%
)
echo ✅ All files added
echo.

echo Step 3: Committing changes...
git commit -m "Initial commit: Flex & Glow Skincare App"
if %errorlevel% neq 0 (
    echo ❌ Error committing changes
    pause
    exit /b %errorlevel%
)
echo ✅ Changes committed
echo.

echo Step 4: Connecting to your GitHub repository...
git remote add origin https://github.com/ASHWINI0WADEKAR/flex---glow-skincare-app.git
if %errorlevel% neq 0 (
    echo ⚠️  Remote already exists, removing and re-adding...
    git remote rm origin
    git remote add origin https://github.com/ASHWINI0WADEKAR/flex---glow-skincare-app.git
)
echo ✅ Connected to your GitHub repository
echo.

echo Step 5: Setting main branch...
git branch -M main
if %errorlevel% neq 0 (
    echo ❌ Error setting main branch
    pause
    exit /b %errorlevel%
)
echo ✅ Main branch set
echo.

echo Step 6: Uploading to GitHub...
echo You may be prompted for your GitHub username and Personal Access Token
echo If you don't have a Personal Access Token, you'll need to create one:
echo 1. Go to https://github.com/settings/tokens
echo 2. Click "Generate new token"
echo 3. Give it a name and select "repo" scope
echo 4. Use the generated token as your password
echo.
git push -u origin main

if %errorlevel% neq 0 (
    echo ❌ Error uploading to GitHub
    echo.
    echo Troubleshooting:
    echo 1. Make sure you have internet connection
    echo 2. Check that your repository URL is correct
    echo 3. If authentication fails, create a Personal Access Token
    echo 4. Make sure you haven't already uploaded files to this repository
    pause
    exit /b %errorlevel%
)

echo.
echo ================================================
echo 🎉 SUCCESS! Your project has been uploaded to GitHub!
echo ================================================
echo.
echo Visit: https://github.com/ASHWINI0WADEKAR/flex---glow-skincare-app
echo to see your uploaded project
echo.
pause