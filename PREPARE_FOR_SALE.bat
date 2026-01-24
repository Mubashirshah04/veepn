@echo off
echo ========================================
echo GEG VPN - Preparing for Codester/CodeCanyon
echo ========================================
echo.

echo [1/6] Cleaning Flutter build files...
if exist "build\" (
    rmdir /s /q "build"
    echo ✓ Removed build/
)

echo.
echo [2/6] Cleaning Gradle cache...
if exist ".gradle\" (
    rmdir /s /q ".gradle"
    echo ✓ Removed .gradle/
)

if exist "android\.gradle\" (
    rmdir /s /q "android\.gradle"
    echo ✓ Removed android/.gradle/
)

if exist "android\app\build\" (
    rmdir /s /q "android\app\build"
    echo ✓ Removed android/app/build/
)

echo.
echo [3/6] Cleaning IDE config files...
if exist ".idea\" (
    rmdir /s /q ".idea"
    echo ✓ Removed .idea/
)

if exist ".vscode\" (
    rmdir /s /q ".vscode"
    echo ✓ Removed .vscode/
)

echo.
echo [4/6] Cleaning iOS build files...
if exist "ios\Pods\" (
    rmdir /s /q "ios\Pods"
    echo ✓ Removed ios/Pods/
)

if exist "ios\.symlinks\" (
    rmdir /s /q "ios\.symlinks"
    echo ✓ Removed ios/.symlinks/
)

if exist "ios\build\" (
    rmdir /s /q "ios\build"
    echo ✓ Removed ios/build/
)

echo.
echo [5/6] Cleaning other cache files...
if exist ".dart_tool\" (
    rmdir /s /q ".dart_tool"
    echo ✓ Removed .dart_tool/
)

if exist "linux\flutter\ephemeral\" (
    rmdir /s /q "linux\flutter\ephemeral"
    echo ✓ Removed linux/flutter/ephemeral/
)

if exist "macos\Flutter\ephemeral\" (
    rmdir /s /q "macos\Flutter\ephemeral"
    echo ✓ Removed macos/Flutter/ephemeral/
)

if exist "windows\flutter\ephemeral\" (
    rmdir /s /q "windows\flutter\ephemeral"
    echo ✓ Removed windows/flutter/ephemeral/
)

echo.
echo [6/6] Removing old APK/AAB files...
if exist "*.apk" (
    del /q "*.apk"
    echo ✓ Removed *.apk files
)

if exist "*.aab" (
    del /q "*.aab"
    echo ✓ Removed *.aab files
)

echo.
echo ========================================
echo ✅ CLEANUP COMPLETE!
echo ========================================
echo.
echo Your project is now ready for ZIP creation.
echo.
echo Next steps:
echo 1. Check the folder size (should be under 100MB)
echo 2. Run CREATE_ZIP.bat to create the final package
echo.
pause
