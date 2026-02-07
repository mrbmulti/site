@echo off
REM -------------------------------
REM publish_website.bat - create GitHub repo and publish via Pages
REM -------------------------------

REM Set default GitHub username
SET "GITHUB_USER=mrbmulti"

REM Available SSH identities
setlocal enabledelayedexpansion
set "IDENTITIES=cpcotton,bmulti,mrbmulti"

REM Default identity matches GITHUB_USER
SET "DEFAULT_IDENTITY=%GITHUB_USER%"

echo Select Git identity or type name [default: %DEFAULT_IDENTITY%]:

REM Display numbered list
set INDEX=1
for %%i in (%IDENTITIES:,= %) do (
    echo !INDEX!. %%i
    set /a INDEX+=1
)

set /p CHOICE=Enter number or type name: 

REM If user pressed Enter, use default
if "%CHOICE%"=="" set "SELECTED=%DEFAULT_IDENTITY%"

REM Map number to identity
set INDEX=1
set FOUND=0
for %%i in (%IDENTITIES:,= %) do (
    if "%CHOICE%"=="!INDEX!" (
        set "SELECTED=%%i"
        set FOUND=1
    )
    set /a INDEX+=1
)

REM If not a number in range, treat input as typed name
if "%FOUND%"=="0" if "%SELECTED%"=="" set "SELECTED=%CHOICE%"

echo Using Git identity: %SELECTED%

REM Set SSH identity and GitHub username
set "GIT_SSH_IDENTITY=%SELECTED%"
set "GIT_SSH_COMMAND=ssh -i "%USERPROFILE%\.ssh\%SELECTED%" -o IdentitiesOnly=yes"
set "GITHUB_USER=%SELECTED%"

REM -------------------------------
REM Ask for repository name (default current folder)
FOR %%F IN (.) DO SET CURR_NAME=%%~nF
SET /P REPO_NAME=Enter repository name [default: %CURR_NAME%]: 
IF "%REPO_NAME%"=="" SET REPO_NAME=%CURR_NAME%
SET REPO_NAME_SAFE=%REPO_NAME: =-%

REM -------------------------------
REM Initialize Git if needed
if not exist ".git" (
    git init
    git add .
    git commit -m "Initial commit"
)

REM -------------------------------
REM Check if repo exists
gh repo view %GITHUB_USER%/%REPO_NAME_SAFE% --json name --silent >nul 2>&1
IF %ERRORLEVEL% NEQ 0 (
    REM Repo does not exist → create it
    gh repo create %GITHUB_USER%/%REPO_NAME_SAFE% --public --source=. --remote=origin --push
) ELSE (
    REM Repo exists → set remote and pull
    git remote set-url origin git@github.com:%GITHUB_USER%/%REPO_NAME_SAFE%.git
    git fetch origin
)

REM -------------------------------
REM Prepare branch for GitHub Pages
SET BRANCH=gh-pages
git rev-parse --verify %BRANCH% >nul 2>&1
IF %ERRORLEVEL% NEQ 0 (
    git checkout -b %BRANCH%
) ELSE (
    git checkout %BRANCH%
)

git push -u origin %BRANCH%

REM -------------------------------
REM Enable GitHub Pages
REM Only works for allowed branches (gh-pages, master, master /docs)
REM Skip API if Pages already enabled
gh api /repos/%GITHUB_USER%/%REPO_NAME_SAFE%/pages --silent >nul 2>&1
IF %ERRORLEVEL% NEQ 0 (
    echo Enabling GitHub Pages for the first time...
    gh api -X POST /repos/%GITHUB_USER%/%REPO_NAME_SAFE%/pages -f branch=%BRANCH%
) ELSE (
    echo GitHub Pages already enabled, skipping API call
)

echo.
echo GitHub Pages website available at:
echo https://%GITHUB_USER%.github.io/%REPO_NAME_SAFE%/
pause
