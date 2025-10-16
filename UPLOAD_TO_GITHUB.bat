@echo off
echo Uploading Flex & Glow App to GitHub
echo ==================================

echo Step 1: Initializing Git repository...
git init
if %errorlevel% neq 0 (
    echo Error initializing Git repository
    pause
    exit /b %errorlevel%
)

echo Step 2: Adding files to Git...
git add .
if %errorlevel% neq 0 (
    echo Error adding files to Git
    pause
    exit /b %errorlevel%
)

echo Step 3: Committing changes...
git commit -m "Initial commit: Flex & Glow Skincare App"
if %errorlevel% neq 0 (
    echo Error committing changes
    pause
    exit /b %errorlevel%
)

echo Step 4: Setting up remote repository...
echo Please replace YOUR_USERNAME and YOUR_REPOSITORY_NAME with your actual GitHub username and repository name
echo Example: git remote add origin https://github.com/johndoe/flexx-gloww-skincare-app.git
set /p repo_url="Enter your GitHub repository URL: "
git remote add origin %repo_url%
if %errorlevel% neq 0 (
    echo Error setting up remote repository
    pause
    exit /b %errorlevel%
)

echo Step 5: Setting main branch...
git branch -M main
if %errorlevel% neq 0 (
    echo Error setting main branch
    pause
    exit /b %errorlevel%
)

echo Step 6: Pushing to GitHub...
echo You may be prompted for your GitHub username and Personal Access Token
git push -u origin main
if %errorlevel% neq 0 (
    echo Error pushing to GitHub
    echo If you get authentication errors, you need to create a Personal Access Token:
    echo 1. Go to GitHub Settings -^> Developer Settings -^> Personal Access Tokens
    echo 2. Generate a new token with "repo" permissions
    echo 3. Use this token instead of your password when prompted
    pause
    exit /b %errorlevel%
)

echo.
echo SUCCESS! Your project has been uploaded to GitHub.
echo.
pause