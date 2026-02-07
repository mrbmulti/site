@echo off

REM -------------------------------
REM gitin.bat - Initialize GitHub repository via SSH and create save.bat
REM -------------------------------
@echo off

SETLOCAL EnableDelayedExpansion
REM Clear "sticky" variables from previous runs
SET "REPO_NAME="
SET "SAFE_DEFAULT="
SET "REPO_NAME_SAFE="
SET "MASTER_DIR="
SET "SOURCE_DIR=""
REM Replace USERNAME with your GitHub username
SET "GITHUB_USER=mrbmulti"

REM Default identity is the original GitHub user
SET "DEFAULT_IDENTITY=%GITHUB_USER%"
REM -------------------------------
REM Propose Git identity or allow custom input
REM -------------------------------


REM -------------------------------
REM Prompt for Git identity (numbered or typed)
REM Selected identity becomes GitHub username and SSH key
REM -------------------------------
setlocal enabledelayedexpansion

REM Available identities
set "IDENTITIES=cpcotton,bmulti,mrbmulti"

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

REM Map number to identity or accept typed name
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
REM If not a number in range, treat input as typed name
if "%FOUND%"=="0" if "%SELECTED%"=="" set "SELECTED=%CHOICE%"

echo Using Git identity: %SELECTED%

REM Set SSH identity and GitHub username
set "GIT_SSH_IDENTITY=%SELECTED%"
set "GIT_SSH_COMMAND=ssh -i "%USERPROFILE%\.ssh\id_%SELECTED%" -o IdentitiesOnly=yes"

set "GITHUB_USER=%SELECTED%"

REM END CHOICES

REM Save current directory
SET "ORIGINAL_DIR=%CD%"

REM Default master directory
SET "DEFAULT_MASTER=C:\shared\git_projects"

REM Prompt for master directory
SET "MASTER_DIR="
SET /P "MASTER_DIR=Enter master directory [default: %DEFAULT_MASTER%]: "
IF "%MASTER_DIR%"=="" SET "MASTER_DIR=%DEFAULT_MASTER%"

REM 1. Define the source
SET "SOURCE_DIR=%CD%"
SET /P "INPUT_DIR=Enter source folder to copy [default: %CD%]: "
IF NOT "%INPUT_DIR%"=="" SET "SOURCE_DIR=%INPUT_DIR%"

REM 2. Get folder name (Fix: Cleaned quotes and syntax)
FOR /F "delims=" %%F IN ("%SOURCE_DIR%") DO SET "SAFE_DEFAULT=%%~nxF"

REM 3. Prompt for repo name
SET "REPO_NAME="
SET /P "REPO_NAME=Enter repository name [default: %SAFE_DEFAULT%]: "
IF "!REPO_NAME!"=="" SET "REPO_NAME=%SAFE_DEFAULT%"

REM Use delayed expansion (!) to prevent the "y" glitch

REM Replace spaces with dashes for GitHub URL
SET "REPO_NAME_SAFE=!REPO_NAME: =-%!"

REM Full path for local repo
SET "FULL_PATH=%MASTER_DIR%\%REPO_NAME_SAFE%"

echo DEBUG: MASTER_DIR is [%MASTER_DIR%]
echo DEBUG: REPO_NAME_SAFE is [%REPO_NAME_SAFE%]
echo DEBUG: FULL_PATH is [%FULL_PATH%]
pause

REM Create folder if it doesn't exist (Fix: Added quotes)
if not exist "%FULL_PATH%" mkdir "%FULL_PATH%"

REM Copy current folder contents to local repo (Fix: Added quotes)
robocopy "%SOURCE_DIR%." "%FULL_PATH%" /E /COPY:DAT /R:2 /W:2 /XF *.log /XD "%MASTER_DIR%"

REM Move into repo folder (Fix: Added quotes)
cd /d "%FULL_PATH%"
echo DEBUG: FULL_PATH is now [%FULL_PATH%]
REM Initialize Git if not already initialized
if not exist ".git" (
    git init
    git add .
    git commit -m "Initial commit"
	
    git branch -M main
) else (
    echo Git repository already exists, skipping init
)



REM Create GitHub repo only if remote origin does not exist
git remote get-url origin >nul 2>&1
IF ERRORLEVEL 1 (
	echo Creating GIT from %FULL_PATH% ]
    gh repo create "%GITHUB_USER%/%REPO_NAME_SAFE%" --private --source="%FULL_PATH%" --push --confirm
    git remote set-url origin "git@github.com:%GITHUB_USER%/%REPO_NAME_SAFE%.git"
) else (
    echo Remote origin already exists
)

REM Show remote status

gh repo list
REM -------------------------------
REM Create save.bat inside the repo folder
REM -------------------------------
echo @echo off > "save.bat"
echo git branch -M main >> "save.bat"
echo git add . >> "save.bat"
echo FOR /F "tokens=1-4 delims=/:- " %%%%a in ("%%date%% %%time%%") DO SET TIMESTAMP=%%%%a-%%%%b-%%%%c_%%%%d >> "save.bat"
echo git commit -m "Update %%TIMESTAMP%%" >> "save.bat"
echo git push -u origin main >> "save.bat"
echo gh repo list >> "save.bat"
echo echo Done >> "save.bat"

REM -------------------------------
REM Create .gitignore
REM -------------------------------
echo # Python bytecode > ".gitignore"
echo __pycache__/ >> ".gitignore"
echo *.pyc >> ".gitignore"
echo *.pyo >> ".gitignore"
echo *.pyd >> ".gitignore"
echo # Virtual environments >> ".gitignore"
echo venv/ >> ".gitignore"
echo env/ >> ".gitignore"
echo .venv/ >> ".gitignore"
echo .env/ >> ".gitignore"
echo # IDE/editor files >> ".gitignore"
echo *.idea/ >> ".gitignore"
echo *.vscode/ >> ".gitignore"
echo # OS-specific files >> ".gitignore"
echo .DS_Store >> ".gitignore"
echo Thumbs.db >> ".gitignore"
echo # Logs and temp files >> ".gitignore"
echo *.log >> ".gitignore"
echo *.tmp >> ".gitignore"
echo # MEDIA files >> ".gitignore"
echo mp3/ >> ".gitignore"
echo mp4/ >> ".gitignore"
echo wav/ >> ".gitignore"
echo jpg/ >> ".gitignore"
echo # IGNORE subdirectory if name starts with _ >> ".gitignore"
echo _*/ >> ".gitignore"

git add .gitignore
git commit -m "Add .gitignore for this project"
gh repo list
pause
REM Run save.bat automatically
call ".\save.bat"

REM Return to original directory
cd /d "%ORIGINAL_DIR%"
echo Returned to original folder: %ORIGINAL_DIR%
pause
exit /b