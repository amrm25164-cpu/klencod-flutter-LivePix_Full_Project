@echo off
set GRADLE_VERSION=8.14.3
set GRADLE_HOME=%USERPROFILE%\.gradle\wrapper\dists\livepix\gradle-%GRADLE_VERSION%
set GRADLE_BIN=%GRADLE_HOME%\bin\gradle.bat
if not exist "%GRADLE_BIN%" (
  echo Please install Gradle 8.14.3 or build this project on a Unix CI runner.
  exit /b 1
)
call "%GRADLE_BIN%" %*
