@echo off
echo Cleaning up locked files before build...

REM Kill any Java processes that might be locking files
taskkill /F /IM java.exe 2>nul

REM Delete potentially locked files
if exist "build\app\intermediates\cxx" (
  rmdir /S /Q "build\app\intermediates\cxx"
  echo Removed cxx directory
)

REM Clean gradle caches that might be causing issues
if exist ".gradle\buildOutputCleanup" (
  rmdir /S /Q ".gradle\buildOutputCleanup"
  echo Removed buildOutputCleanup cache
)

echo Clean-up completed.


