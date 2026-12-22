@echo off
setlocal
set "JAR_PATH=%~dp0..\duojia-admin\target\duojia-admin.jar"
if not exist "%JAR_PATH%" (
    echo Build the application with mvn package first.
    exit /b 1
)
java -Xms256m -Xmx1024m -jar "%JAR_PATH%" %*
