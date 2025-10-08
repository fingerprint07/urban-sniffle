@echo off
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
    ECHO   [OK] Python found: !PYTHON_VERSION!
    GOTO python_done
)
ECHO   - Python not found. Installing Python 3.11.9...
ECHO   - Downloading Python installer...
powershell -Command "try { $webClient = New-Object System.Net.WebClient; $webClient.Headers.Add('User-Agent', 'Mozilla/5.0'); $webClient.DownloadFile('https://www.python.org/ftp/python/3.11.9/python-3.11.9-amd64.exe', '%TEMP_DIR%\python-installer.exe'); Write-Host '   - Download completed' } catch { Write-Host '   - ERROR: Download failed:' $_.Exception.Message; exit 1 }"
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to download Python installer.
    GOTO cleanup_exit
)
ECHO   - Installing Python...
"%TEMP_DIR%\python-installer.exe" /quiet InstallAllUsers=1 PrependPath=1 Include_test=0
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install Python.
    GOTO cleanup_exit
)
ECHO   - Refreshing environment variables...
call refreshenv >nul 2>&1
for /f "tokens=*" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
ECHO   [OK] Python installed: !PYTHON_VERSION!

:python_done

:: Check for Node.js
node --version >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('node --version 2^>^&1') do set NODE_VERSION=%%i
    ECHO   [OK] Node.js found: !NODE_VERSION!
    GOTO node_done
)
ECHO   - Node.js not found. Installing Node.js 20.15.1...
ECHO   - Downloading Node.js installer...
powershell -Command "try { $webClient = New-Object System.Net.WebClient; $webClient.Headers.Add('User-Agent', 'Mozilla/5.0'); $webClient.DownloadFile('https://nodejs.org/dist/v20.15.1/node-v20.15.1-x64.msi', '%TEMP_DIR%\nodejs-installer.msi'); Write-Host '   - Download completed' } catch { Write-Host '   - ERROR: Download failed:' $_.Exception.Message; exit 1 }"
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to download Node.js installer.
    GOTO cleanup_exit
)
ECHO   - Installing Node.js...
msiexec /i "%TEMP_DIR%\nodejs-installer.msi" /quiet /norestart
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install Node.js.
    GOTO cleanup_exit
)
ECHO   - Refreshing environment variables...
call refreshenv >nul 2>&1
for /f "tokens=*" %%i in ('node --version 2^>^&1') do set NODE_VERSION=%%i
ECHO   [OK] Node.js installed: !NODE_VERSION!

:node_done

:: Check for QPDF
qpdf --version >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('qpdf --version 2^>^&1') do set QPDF_VERSION=%%i
    ECHO   [OK] QPDF found: !QPDF_VERSION!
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
ECHO   [OK] QPDF installed: !QPDF_VERSION!

:qpdf_done

:: Check for 7-Zip
7z >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    ECHO   [OK] 7-Zip found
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
ECHO   [OK] 7-Zip installed

:sevenzip_done

:: Check for wkhtmltopdf
wkhtmltopdf --version >nul 2>&1
IF %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('wkhtmltopdf --version 2^>^&1') do set WKHTML_VERSION=%%i
    ECHO   [OK] wkhtmltopdf found: !WKHTML_VERSION!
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
for /f "tokens=*" %%i in ('wkhtmltopdf --version 2^>^&1') do set WKHTML_VERSION=%%i
ECHO   [OK] wkhtmltopdf installed: !WKHTML_VERSION!

:wkhtml_done

:: 4. Install Node.js dependencies
ECHO.
ECHO Installing Node.js dependencies...
npm install
IF %ERRORLEVEL% NEQ 0 (
    ECHO   - FAILED to install Node.js dependencies.
    GOTO cleanup_exit
)
ECHO   [OK] Node.js dependencies installed successfully

:: 5. Cleanup and completion
:cleanup_exit
if exist "%TEMP_DIR%" rmdir /s /q "%TEMP_DIR%" >nul 2>&1

ECHO.
ECHO ========================================
ECHO Installation completed successfully!
ECHO ========================================
ECHO.
ECHO You can now run the Blue Node Mailer application.
ECHO.
PAUSE
EXIT /B 0
