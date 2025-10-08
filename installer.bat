@echo off
:: Set console to UTF-8 to prevent character display issues.
chcp 65001 >nul
SETLOCAL ENABLEDELAYEDEXPANSION

ECHO --- Blue Node Mailer Installer ---
ECHO.

:: 1. Administrator Privileges Check
ECHO Checking for administrator privileges...
NET SESSION >nul 2>&1
IF %ERRORLEVEL% NEQ 0 (
    ECHO.
    ECHO This script requires administrator privileges to install software.
    ECHO Please right-click on this file and select "Run as administrator"
    ECHO.
    ECHO Alternatively, press any key to attempt automatic elevation...
    pause >nul
    ECHO Attempting to re-launch with administrator privileges...
    powershell -Command "Start-Process '%~f0' -Verb RunAs" 2>nul
    IF %ERRORLEVEL% NEQ 0 (
        ECHO.
        ECHO FAILED to elevate privileges automatically.
        ECHO Please manually run this script as administrator.
        ECHO.
        pause
        EXIT /B 1
    )
    ECHO Re-launching... You can close this window.
    timeout /t 3 >nul
    EXIT /B 0
)
ECHO   - Success: Running as Administrator.
ECHO.

:: 2. Chocolatey Package Manager Installation
ECHO Checking for Chocolatey package manager...
choco -v >nul 2>&1
IF %ERRORLEVEL% EQU 0 GOTO choco_exists

ECHO   - Chocolatey not found. Installing now (this may take a moment)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))"
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install Chocolatey. The script cannot continue.
    pause
    EXIT /B 1
)
ECHO   - Chocolatey has been installed.
ECHO   - IMPORTANT: Please close this window and run the script again.
pause
EXIT /B 0

:choco_exists
ECHO   - Chocolatey is already installed.
ECHO.

:: 3. Dependency Installation
ECHO Checking for required software...

:: Check for Python
python --version >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
    ECHO   - Python found: !PYTHON_VERSION!
    GOTO python_done
)
ECHO   - Python not found. Installing...
call choco install python -y
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install Python.
    pause
    EXIT /B 1
)
for /f "tokens=*" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
ECHO   - Python installed: !PYTHON_VERSION!
:python_done

:: Check for Node.js
node -v >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('node -v 2^>^&1') do set NODE_VERSION=%%i
    ECHO   - Node.js found: !NODE_VERSION!
    GOTO node_done
)
ECHO   - Node.js not found. Installing...
call choco install nodejs -y
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install Node.js.
    pause
    EXIT /B 1
)
for /f "tokens=*" %%i in ('node -v 2^>^&1') do set NODE_VERSION=%%i
ECHO   - Node.js installed: !NODE_VERSION!
:node_done

:: Check for QPDF
qpdf --version >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('qpdf --version 2^>^&1') do set QPDF_VERSION=%%i
    ECHO   - QPDF found: !QPDF_VERSION!
    GOTO qpdf_done
)
ECHO   - QPDF not found. Installing...
call choco install qpdf -y
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install QPDF.
    pause
    EXIT /B 1
)
for /f "tokens=*" %%i in ('qpdf --version 2^>^&1') do set QPDF_VERSION=%%i
ECHO   - QPDF installed: !QPDF_VERSION!
:qpdf_done

:: Check for 7-Zip
7z >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('7z 2^>^&1 ^| findstr /C:"7-Zip"') do set SEVENZIP_VERSION=%%i
    ECHO   - 7-Zip found: !SEVENZIP_VERSION!
    GOTO sevenzip_done
)
ECHO   - 7-Zip not found. Installing...
call choco install 7zip.install -y --force
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install 7-Zip.
    pause
    EXIT /B 1
)
for /f "tokens=*" %%i in ('7z 2^>^&1 ^| findstr /C:"7-Zip"') do set SEVENZIP_VERSION=%%i
ECHO   - 7-Zip installed: !SEVENZIP_VERSION!
:sevenzip_done

:: Check for wkhtmltopdf
wkhtmltopdf --version >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('wkhtmltopdf --version 2^>^&1') do set WKHTML_VERSION=%%i
    ECHO   - wkhtmltopdf found: !WKHTML_VERSION!
    GOTO wkhtml_done
)
ECHO   - wkhtmltopdf not found. This is required for high-quality PDF generation.
ECHO   - Installing wkhtmltopdf (includes wkhtmltoimage)...
call choco install wkhtmltopdf -y
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install wkhtmltopdf via Chocolatey.
    ECHO   - Attempting manual installation...
    ECHO   - Opening download page: https://wkhtmltopdf.org/downloads.html
    ECHO   - Please download and install wkhtmltox-0.12.6-1.msvc2015-win64.exe
    ECHO   - Make sure to check 'Add to PATH' during installation!
    ECHO.
    start https://wkhtmltopdf.org/downloads.html
    ECHO   - After manual installation, press any key to continue...
    pause >nul
    
    :: Verify manual installation worked
    wkhtmltopdf --version >nul 2>&1
    IF %ERRORLEVEL% NEQ 0 (
        ECHO   - ERROR: wkhtmltopdf still not found after manual installation.
        ECHO   - Please ensure it's properly installed and added to PATH.
        ECHO   - You may need to restart your command prompt.
        ECHO.
        pause
        EXIT /B 1
    )
    ECHO   - Manual installation successful!
)
for /f "tokens=*" %%i in ('wkhtmltopdf --version 2^>^&1') do set WKHTML_VERSION=%%i
ECHO   - wkhtmltopdf installed: !WKHTML_VERSION!

:: Verify wkhtmltoimage is also available
wkhtmltoimage --version >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    ECHO   - wkhtmltoimage is also available (used for image-based PDFs)
) ELSE (
    ECHO   - WARNING: wkhtmltoimage not found (should be included with wkhtmltopdf)
)
:wkhtml_done

ECHO   - All required software is present or installed.
ECHO.

:: 4. Install Project Dependencies
ECHO Installing Node.js project dependencies...
cd /d "%~dp0"

:: Check if package.json exists
IF NOT EXIST "package.json" (
    ECHO   - ERROR: package.json not found in current directory.
    ECHO   - Current directory: %CD%
    ECHO   - Make sure you're running this script from the project folder.
    ECHO.
    pause
    EXIT /B 1
)

ECHO   - Running npm install (this may take a few minutes)...
call npm install --silent --no-audit --no-fund
IF %ERRORLEVEL% NEQ 0 (
    ECHO.
    ECHO   - FAILED to install project dependencies.
    ECHO   - Error code: %ERRORLEVEL%
    ECHO   - Running npm install again with verbose output to show errors...
    ECHO.
    call npm install
    ECHO.
    ECHO   - Troubleshooting steps:
    ECHO     1. Check your internet connection
    ECHO     2. Try running: npm cache clean --force
    ECHO     3. Delete node_modules folder if it exists and try again
    ECHO     4. Make sure Node.js is properly installed
    ECHO.
    pause
    EXIT /B 1
)
ECHO   - Project dependencies installed successfully.
ECHO.

:: 5. Final verification
IF EXIST "node_modules" (
    ECHO   - Verification: node_modules folder created successfully.
) ELSE (
    ECHO   - WARNING: node_modules folder not found after installation.
)

ECHO.
ECHO =================================
ECHO      Installation Complete!
ECHO =================================
ECHO.
ECHO Your Blue Node Mailer is now ready with:
ECHO   ✓ High-quality PDF generation (wkhtmltopdf)
ECHO   ✓ All Node.js dependencies installed
ECHO   ✓ Supporting tools configured
ECHO.
ECHO You can now run the application with: node main.js
ECHO.
ECHO PDF Features Available:
ECHO   - Direct HTML-to-PDF conversion (capture_image: "off")  
ECHO   - Image-based PDF conversion (capture_image: "on")
ECHO   - Configure in config/setup.json under pdf_attachment
ECHO.
ECHO Press any key to exit...
pause >nul
EXIT /B 0
