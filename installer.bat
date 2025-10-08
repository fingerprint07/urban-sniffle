@echo off
:: Set console to UTF-8 to prevent character display issues.
chcp 65001 >nul
SETLOCAL ENABLEDELAYEDEXPANSION
title Blue Node Mailer Installer
color 0B

ECHO --- Blue Node Mailer Installer ---
ECHO.

:: 1. Administrator Privileges Check
ECHO Checking for administrator privileges...
NET SESSION >nul 2>&1
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - Elevating to administrator privileges...
    ECHO   - Please click "Yes" when prompted by Windows UAC
    powershell -Command "Start-Process '%~f0' -Verb RunAs" >nul 2>&1
    EXIT /B 0
)
ECHO   - Success: Running as Administrator.
ECHO.

:: 2. Create temporary download directory
set "TEMP_DIR=%TEMP%\BlueNodeMailer_Setup"
if exist "%TEMP_DIR%" rmdir /s /q "%TEMP_DIR%" >nul 2>&1
mkdir "%TEMP_DIR%" >nul 2>&1

:: 3. Dependency Installation
ECHO Checking for required software...
ECHO.

:: Check for Python
python --version >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
    ECHO   ✓ Python found: !PYTHON_VERSION!
    GOTO python_done
)
ECHO   - Python not found. Installing Python 3.11.9...
ECHO   - Downloading Python installer...
powershell -Command "try { $webClient = New-Object System.Net.WebClient; $webClient.Headers.Add('User-Agent', 'Mozilla/5.0'); $webClient.DownloadFile('https://www.python.org/ftp/python/3.11.9/python-3.11.9-amd64.exe', '%TEMP_DIR%\python-installer.exe'); Write-Host '   - Download completed' } catch { Write-Host '   - ERROR: Download failed:' $_.Exception.Message; exit 1 }"
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to download Python installer.
    GOTO cleanup_exit
)
ECHO   - Installing Python (this may take a few minutes)...
"%TEMP_DIR%\python-installer.exe" /quiet InstallAllUsers=1 PrependPath=1 Include_test=0
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install Python.
    GOTO cleanup_exit
)
ECHO   - Refreshing environment variables...
call refreshenv >nul 2>&1
for /f "tokens=*" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
ECHO   ✓ Python installed: !PYTHON_VERSION!
:python_done

:: Check for Node.js
node -v >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('node -v 2^>^&1') do set NODE_VERSION=%%i
    ECHO   ✓ Node.js found: !NODE_VERSION!
    GOTO node_done
)
ECHO   - Node.js not found. Installing Node.js LTS...
ECHO   - Downloading Node.js installer...
powershell -Command "try { $webClient = New-Object System.Net.WebClient; $webClient.Headers.Add('User-Agent', 'Mozilla/5.0'); $webClient.DownloadFile('https://nodejs.org/dist/v20.11.1/node-v20.11.1-x64.msi', '%TEMP_DIR%\nodejs-installer.msi'); Write-Host '   - Download completed' } catch { Write-Host '   - ERROR: Download failed:' $_.Exception.Message; exit 1 }"
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to download Node.js installer.
    GOTO cleanup_exit
)
ECHO   - Installing Node.js (this may take a few minutes)...
msiexec /i "%TEMP_DIR%\nodejs-installer.msi" /quiet /norestart
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install Node.js.
    GOTO cleanup_exit
)
ECHO   - Refreshing environment variables...
call refreshenv >nul 2>&1
for /f "tokens=*" %%i in ('node -v 2^>^&1') do set NODE_VERSION=%%i
ECHO   ✓ Node.js installed: !NODE_VERSION!
:node_done

:: Check for QPDF
qpdf --version >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('qpdf --version 2^>^&1') do set QPDF_VERSION=%%i
    ECHO   ✓ QPDF found: !QPDF_VERSION!
    GOTO qpdf_done
)
ECHO   - QPDF not found. Installing QPDF...
ECHO   - Downloading QPDF installer...
powershell -Command "try { $webClient = New-Object System.Net.WebClient; $webClient.Headers.Add('User-Agent', 'Mozilla/5.0'); $webClient.DownloadFile('https://github.com/qpdf/qpdf/releases/download/v12.2.0/qpdf-12.2.0-mingw32.exe', '%TEMP_DIR%\qpdf-installer.exe'); Write-Host '   - Download completed' } catch { Write-Host '   - ERROR: Download failed:' $_.Exception.Message; exit 1 }"
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to download QPDF installer.
    GOTO cleanup_exit
)
ECHO   - Installing QPDF...
"%TEMP_DIR%\qpdf-installer.exe" /S
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install QPDF.
    GOTO cleanup_exit
)
for /f "tokens=*" %%i in ('qpdf --version 2^>^&1') do set QPDF_VERSION=%%i
ECHO   ✓ QPDF installed: !QPDF_VERSION!
:qpdf_done

:: Check for 7-Zip
7z >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('7z 2^>^&1 ^| findstr /C:"7-Zip"') do set SEVENZIP_VERSION=%%i
    ECHO   ✓ 7-Zip found: !SEVENZIP_VERSION!
    GOTO sevenzip_done
)
ECHO   - 7-Zip not found. Installing 7-Zip...
ECHO   - Downloading 7-Zip installer...
powershell -Command "try { $webClient = New-Object System.Net.WebClient; $webClient.Headers.Add('User-Agent', 'Mozilla/5.0'); $webClient.DownloadFile('https://www.7-zip.org/a/7z2301-x64.exe', '%TEMP_DIR%\7zip-installer.exe'); Write-Host '   - Download completed' } catch { Write-Host '   - ERROR: Download failed:' $_.Exception.Message; exit 1 }"
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to download 7-Zip installer.
    GOTO cleanup_exit
)
ECHO   - Installing 7-Zip...
"%TEMP_DIR%\7zip-installer.exe" /S
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install 7-Zip.
    GOTO cleanup_exit
)
ECHO   - Adding 7-Zip to system PATH...
powershell -Command "[Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';C:\Program Files\7-Zip', 'Machine')" >nul 2>&1
set "PATH=%PATH%;C:\Program Files\7-Zip"
for /f "tokens=*" %%i in ('7z 2^>^&1 ^| findstr /C:"7-Zip"') do set SEVENZIP_VERSION=%%i
ECHO   ✓ 7-Zip installed: !SEVENZIP_VERSION!
:sevenzip_done

:: Check for wkhtmltopdf
wkhtmltopdf --version >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('wkhtmltopdf --version 2^>^&1') do set WKHTML_VERSION=%%i
    ECHO   ✓ wkhtmltopdf found: !WKHTML_VERSION!
    GOTO wkhtml_done
)
ECHO   - wkhtmltopdf not found. Installing wkhtmltopdf...
ECHO   - Downloading wkhtmltopdf installer...
powershell -Command "try { $webClient = New-Object System.Net.WebClient; $webClient.Headers.Add('User-Agent', 'Mozilla/5.0'); $webClient.DownloadFile('https://github.com/wkhtmltopdf/packaging/releases/download/0.12.6-1/wkhtmltox-0.12.6-1.msvc2015-win64.exe', '%TEMP_DIR%\wkhtmltopdf-installer.exe'); Write-Host '   - Download completed' } catch { Write-Host '   - ERROR: Download failed:' $_.Exception.Message; exit 1 }"
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to download wkhtmltopdf installer.
    GOTO cleanup_exit
)
ECHO   - Installing wkhtmltopdf...
"%TEMP_DIR%\wkhtmltopdf-installer.exe" /S
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install wkhtmltopdf.
    GOTO cleanup_exit
)
ECHO   - Adding wkhtmltopdf to system PATH...
powershell -Command "[Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';C:\Program Files\wkhtmltopdf\bin', 'Machine')" >nul 2>&1
set "PATH=%PATH%;C:\Program Files\wkhtmltopdf\bin"
for /f "tokens=*" %%i in ('wkhtmltopdf --version 2^>^&1') do set WKHTML_VERSION=%%i
ECHO   ✓ wkhtmltopdf installed: !WKHTML_VERSION!

:: Verify wkhtmltoimage is also available
wkhtmltoimage --version >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    ECHO   ✓ wkhtmltoimage is also available (used for image-based PDFs)
) ELSE (
    ECHO   - WARNING: wkhtmltoimage not found (should be included with wkhtmltopdf)
)
:wkhtml_done

ECHO.
ECHO   ✓ All required software is present or installed.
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
    GOTO cleanup_exit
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
    GOTO cleanup_exit
)
ECHO   ✓ Project dependencies installed successfully.
ECHO.

:: 5. Final verification
IF EXIST "node_modules" (
    ECHO   ✓ Verification: node_modules folder created successfully.
) ELSE (
    ECHO   - WARNING: node_modules folder not found after installation.
)

:: Cleanup temporary files
:cleanup
if exist "%TEMP_DIR%" rmdir /s /q "%TEMP_DIR%" >nul 2>&1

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
ECHO Installation completed successfully in 10 seconds...
timeout /t 10 >nul
EXIT /B 0

:cleanup_exit
if exist "%TEMP_DIR%" rmdir /s /q "%TEMP_DIR%" >nul 2>&1
ECHO.
ECHO Installation failed. Please check the errors above and try again.
ECHO This window will close in 10 seconds...
timeout /t 10 >nul
EXIT /B 1
