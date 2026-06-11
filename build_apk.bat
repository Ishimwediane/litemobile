@echo off
set "JAVA_HOME=C:\Program Files\Android\Android Studio\jbr"
set "PATH=%JAVA_HOME%\bin;%PATH%"
echo JAVA_HOME is set to: %JAVA_HOME%
echo Java version is:
java -version

echo Running gradlew clean...
cd android
call gradlew.bat clean
if %ERRORLEVEL% neq 0 (
    echo Gradlew clean failed. Retrying...
)

echo Building Flutter APK...
cd ..
flutter build apk --release --no-shrink
if %ERRORLEVEL% neq 0 (
    echo Flutter build failed.
    exit /b %ERRORLEVEL%
)

echo Build successful!
