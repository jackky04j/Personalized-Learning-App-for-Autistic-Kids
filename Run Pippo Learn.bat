@echo off
setlocal
cd /d "%~dp0"

set "FLUTTER=C:\src\flutter\bin\flutter.bat"
if not exist "%FLUTTER%" (
    where flutter >nul 2>nul
    if errorlevel 1 (
        echo Flutter was not found at C:\src\flutter or on PATH.
        echo Install Flutter or update the FLUTTER path in this launcher.
        pause
        exit /b 1
    )
    set "FLUTTER=flutter"
)

set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
if not exist "%ADB%" (
    where adb >nul 2>nul
    if errorlevel 1 (
        echo ADB was not found in the Android SDK or on PATH.
        pause
        exit /b 1
    )
    set "ADB=adb"
)

echo.
echo Checking for one authorized Android device...
call "%ADB%" get-state >nul 2>nul
if errorlevel 1 (
    echo No single authorized Android device is available.
    echo Unlock the phone, reconnect USB debugging, and disconnect other Android devices.
    call "%ADB%" devices -l
    pause
    exit /b 1
)

echo Connected devices:
call "%FLUTTER%" devices
if errorlevel 1 (
    echo.
    echo Could not query Flutter devices. Check your Flutter and Android SDK setup.
    pause
    exit /b 1
)

echo.
echo Building Pippo Learn...
call "%FLUTTER%" build apk --debug
if errorlevel 1 (
    echo.
    echo The Android debug build failed. Check the messages above.
    pause
    exit /b 1
)

echo.
echo Installing the APK using ADB non-streaming mode...
call "%ADB%" get-state >nul 2>nul
if errorlevel 1 (
    echo The Android device disconnected during the build. Reconnect it and run this launcher again.
    call "%ADB%" devices -l
    pause
    exit /b 1
)
call "%ADB%" devices -l
call "%ADB%" install --no-streaming -r -t "build\app\outputs\flutter-apk\app-debug.apk"
if errorlevel 1 (
    echo.
    echo APK installation failed. Keep the phone unlocked and accept any USB install prompt.
    echo If multiple Android devices are connected, disconnect the others and try again.
    pause
    exit /b 1
)

call "%ADB%" shell pm path com.vcet.pippo_learn 2>nul | findstr /b /c:"package:" >nul
if errorlevel 1 (
    echo.
    echo ADB did not confirm that Pippo Learn was installed.
    call "%ADB%" devices -l
    pause
    exit /b 1
)

echo.
echo Launching Pippo Learn...
call "%ADB%" shell monkey -p com.vcet.pippo_learn -c android.intent.category.LAUNCHER 1
if errorlevel 1 (
    echo.
    echo Installation was confirmed, but Android could not launch Pippo Learn.
    pause
    exit /b 1
)

echo.
echo Pippo Learn is running on your phone. You may close this window.
endlocal
