@echo off
:: ===================================================================
:: Dev Drive Package Cache Setup Script
:: Based on Microsoft Learn documentation
:: ===================================================================

title Dev Drive Package Cache Setup
setlocal EnableExtensions

:: 1. Check for Administrator privileges (required for setx /M)
net session >nul 2>&1
if %errorlevel% neq 0 (
    color 0C
    echo [ERROR] Administrator privileges required!
    echo This script uses 'setx /M' to create global environment variables.
    echo Please right-click this script and select "Run as administrator".
    pause
    exit /b 1
)

color 0A
echo ===================================================================
echo  Dev Drive Package Cache Setup
echo ===================================================================
echo.

:: 2. Get Dev Drive Letter
:AskDriveLetter
set /p "DRIVE_LETTER=Enter the letter of your Dev Drive (e.g., X): "
if "%DRIVE_LETTER%"=="" (
    echo [ERROR] You must enter a drive letter.
    goto AskDriveLetter
)

:: Strip everything except the first character (in case they typed D: or D:\)
set "DRIVE_LETTER=%DRIVE_LETTER:~0,1%"
set "DEV_DRIVE_PATH=%DRIVE_LETTER%:"

if not exist "%DEV_DRIVE_PATH%\" (
    echo [ERROR] Drive %DEV_DRIVE_PATH% does not exist or is not mounted.
    goto AskDriveLetter
)

echo Selected Dev Drive: %DEV_DRIVE_PATH%
echo.

:: 3. Define Directories
set "PKG_DIR=%DEV_DRIVE_PATH%\packages"
set "NPM_DIR=%PKG_DIR%\npm"
set "VCPKG_DIR=%PKG_DIR%\vcpkg"
set "PIP_DIR=%PKG_DIR%\pip"
set "CARGO_DIR=%PKG_DIR%\cargo"
set "MAVEN_DIR=%PKG_DIR%\maven"
set "GRADLE_DIR=%PKG_DIR%\gradle"
set "NUGET_DIR=%PKG_DIR%\nuget"

:: 4. Create Directories
echo Creating package directories on %DEV_DRIVE_PATH% ...
mkdir "%NPM_DIR%" >nul 2>&1
mkdir "%VCPKG_DIR%" >nul 2>&1
mkdir "%PIP_DIR%" >nul 2>&1
mkdir "%CARGO_DIR%" >nul 2>&1
mkdir "%MAVEN_DIR%" >nul 2>&1
mkdir "%GRADLE_DIR%" >nul 2>&1
mkdir "%NUGET_DIR%" >nul 2>&1
echo Directories created successfully.
echo.

:: 5. Set Environment Variables
echo Setting global environment variables...
echo.

setx /M npm_config_cache "%NPM_DIR%" >nul && echo  [OK] npm_config_cache = %NPM_DIR% || echo  [FAIL] npm_config_cache
setx /M NUGET_PACKAGES "%NUGET_DIR%" >nul && echo  [OK] NUGET_PACKAGES = %NUGET_DIR% || echo  [FAIL] NUGET_PACKAGES
setx /M VCPKG_DEFAULT_BINARY_CACHE "%VCPKG_DIR%" >nul && echo  [OK] VCPKG_DEFAULT_BINARY_CACHE = %VCPKG_DIR% || echo  [FAIL] VCPKG_DEFAULT_BINARY_CACHE
setx /M PIP_CACHE_DIR "%PIP_DIR%" >nul && echo  [OK] PIP_CACHE_DIR = %PIP_DIR% || echo  [FAIL] PIP_CACHE_DIR
setx /M CARGO_HOME "%CARGO_DIR%" >nul && echo  [OK] CARGO_HOME = %CARGO_DIR% || echo  [FAIL] CARGO_HOME
setx /M MAVEN_OPTS "-Dmaven.repo.local=%MAVEN_DIR%" >nul && echo  [OK] MAVEN_OPTS = "-Dmaven.repo.local=%MAVEN_DIR%" || echo  [FAIL] MAVEN_OPTS
setx /M GRADLE_USER_HOME "%GRADLE_DIR%" >nul && echo  [OK] GRADLE_USER_HOME = %GRADLE_DIR% || echo  [FAIL] GRADLE_USER_HOME

echo.

:: 6. Offer to move existing caches
echo ===================================================================
echo  Move Existing Caches (Optional)
echo ===================================================================
echo If you already have existing package caches on your C: drive, you can move 
echo them to the new Dev Drive to avoid redownloading packages.
echo.
echo NOTE: Please close IDEs (VS Code, Visual Studio), Terminals, and running 
echo servers (like Node.js, Python, etc.) to prevent file locking issues.
echo.
set /p MOVE_CACHES="Do you want to attempt to move existing caches? (Y/N): "
if /i '%MOVE_CACHES%'=='Y' (
    echo.
    echo Moving caches...
    
    :: NPM
    if exist "%AppData%\npm-cache" (
        echo  - Moving npm cache (from AppData)...
        robocopy "%AppData%\npm-cache" "%NPM_DIR%" /E /MOVE /R:1 /W:1 /NFL /NDL /NJH /NJS /nc /ns /np >nul
    ) else if exist "%LocalAppData%\npm-cache" (
        echo  - Moving npm cache (from LocalAppData)...
        robocopy "%LocalAppData%\npm-cache" "%NPM_DIR%" /E /MOVE /R:1 /W:1 /NFL /NDL /NJH /NJS /nc /ns /np >nul
    ) else (
        echo  - npm cache not found, skipping.
    )

    :: NuGet
    if exist "%USERPROFILE%\.nuget\packages" (
        echo  - Moving NuGet packages...
        robocopy "%USERPROFILE%\.nuget\packages" "%NUGET_DIR%" /E /MOVE /R:1 /W:1 /NFL /NDL /NJH /NJS /nc /ns /np >nul
    ) else (
        echo  - NuGet packages not found, skipping.
    )

    :: vcpkg
    if exist "%LOCALAPPDATA%\vcpkg\archives" (
        echo  - Moving vcpkg archives (from LocalAppData)...
        robocopy "%LOCALAPPDATA%\vcpkg\archives" "%VCPKG_DIR%" /E /MOVE /R:1 /W:1 /NFL /NDL /NJH /NJS /nc /ns /np >nul
    ) else if exist "%APPDATA%\vcpkg\archives" (
        echo  - Moving vcpkg archives (from AppData)...
        robocopy "%APPDATA%\vcpkg\archives" "%VCPKG_DIR%" /E /MOVE /R:1 /W:1 /NFL /NDL /NJH /NJS /nc /ns /np >nul
    ) else (
        echo  - vcpkg archives not found, skipping.
    )

    :: Pip
    if exist "%LocalAppData%\pip\Cache" (
        echo  - Moving Pip cache...
        robocopy "%LocalAppData%\pip\Cache" "%PIP_DIR%" /E /MOVE /R:1 /W:1 /NFL /NDL /NJH /NJS /nc /ns /np >nul
    ) else (
        echo  - Pip cache not found, skipping.
    )

    :: Cargo
    if exist "%USERPROFILE%\.cargo" (
        echo  - Moving Cargo home...
        robocopy "%USERPROFILE%\.cargo" "%CARGO_DIR%" /E /MOVE /R:1 /W:1 /NFL /NDL /NJH /NJS /nc /ns /np >nul
    ) else (
        echo  - Cargo home not found, skipping.
    )

    :: Maven
    if exist "%USERPROFILE%\.m2\repository" (
        echo  - Moving Maven repository...
        robocopy "%USERPROFILE%\.m2\repository" "%MAVEN_DIR%" /E /MOVE /R:1 /W:1 /NFL /NDL /NJH /NJS /nc /ns /np >nul
    ) else (
        echo  - Maven repository not found, skipping.
    )

    :: Gradle
    if exist "%USERPROFILE%\.gradle" (
        echo  - Moving Gradle home...
        robocopy "%USERPROFILE%\.gradle" "%GRADLE_DIR%" /E /MOVE /R:1 /W:1 /NFL /NDL /NJH /NJS /nc /ns /np >nul
    ) else (
        echo  - Gradle home not found, skipping.
    )
    
    echo.
    echo Cache moving process completed.
) else (
    echo Skipping cache move. You can manually move them later if needed.
)

:: 7. Final Instructions
echo.
echo ===================================================================
echo  Setup Complete!
echo ===================================================================
echo.
echo IMPORTANT NEXT STEPS:
echo 1. You MUST restart all open console windows, IDEs (like Visual Studio or VS Code), 
echo    or reboot your device for the new environment variables to take effect.
echo 2. For NuGet, you can verify the global-packages folder by running:
echo    dotnet nuget locals global-packages --list
echo.
echo For more information, visit:
echo https://learn.microsoft.com/en-us/windows/dev-drive/#storing-package-cache-on-dev-drive
echo.
pause