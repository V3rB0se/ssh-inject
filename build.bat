@echo off
REM build script for windows
REM same as build.sh but for cmd

setlocal enabledelayedexpansion

set BINARY_NAME=ssh-inject
set VERSION=1.0.0
set BUILD_DIR=build
set LDFLAGS=-ldflags "-s -w"

if "%1"=="" goto build
if "%1"=="build" goto build
if "%1"=="all" goto build_all
if "%1"=="clean" goto clean
if "%1"=="install" goto install

echo usage: build.bat [build^|all^|clean^|install]
goto end

:build
echo building...
go build %LDFLAGS% -o %BINARY_NAME%.exe .
echo done -^> %BINARY_NAME%.exe
goto end

:build_all
echo building for all platforms...
if not exist %BUILD_DIR% mkdir %BUILD_DIR%

echo   linux/amd64
set GOOS=linux
set GOARCH=amd64
go build %LDFLAGS% -o %BUILD_DIR%\%BINARY_NAME%-linux-amd64 .

echo   linux/arm64
set GOOS=linux
set GOARCH=arm64
go build %LDFLAGS% -o %BUILD_DIR%\%BINARY_NAME%-linux-arm64 .

echo   darwin/amd64
set GOOS=darwin
set GOARCH=amd64
go build %LDFLAGS% -o %BUILD_DIR%\%BINARY_NAME%-darwin-amd64 .

echo   darwin/arm64
set GOOS=darwin
set GOARCH=arm64
go build %LDFLAGS% -o %BUILD_DIR%\%BINARY_NAME%-darwin-arm64 .

echo   windows/amd64
set GOOS=windows
set GOARCH=amd64
go build %LDFLAGS% -o %BUILD_DIR%\%BINARY_NAME%-windows-amd64.exe .

echo   windows/arm64
set GOOS=windows
set GOARCH=arm64
go build %LDFLAGS% -o %BUILD_DIR%\%BINARY_NAME%-windows-arm64.exe .

echo.
echo all done, check .\%BUILD_DIR%\
dir %BUILD_DIR%
goto end

:clean
echo cleaning...
if exist %BINARY_NAME%.exe del %BINARY_NAME%.exe
if exist %BUILD_DIR% rmdir /s /q %BUILD_DIR%
echo cleaned
goto end

:install
echo building...
go build %LDFLAGS% -o %BINARY_NAME%.exe .
echo.
echo copy %BINARY_NAME%.exe somewhere in your PATH
echo example: copy %BINARY_NAME%.exe C:\Windows\System32\
goto end

:end
endlocal
