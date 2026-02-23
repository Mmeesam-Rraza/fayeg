@echo off
setlocal
set DIR=%~dp0
set APP_BASE_NAME=%~n0
set APP_HOME=%DIR%

set DEFAULT_JVM_OPTS="-Xmx64m" "-Xms64m"

if exist "%APP_HOME%gradle\wrapper\gradle-wrapper.jar" (
  set CLASSPATH=%APP_HOME%gradle\wrapper\gradle-wrapper.jar
) else (
  echo ERROR: gradle-wrapper.jar is missing at %APP_HOME%gradle\wrapper\gradle-wrapper.jar
  exit /b 1
)

if not "%JAVA_HOME%"=="" (
  set JAVACMD=%JAVA_HOME%\bin\java.exe
) else (
  set JAVACMD=java
)

if not exist "%JAVACMD%" (
  echo ERROR: JAVA_HOME is set to an invalid directory: %JAVA_HOME%
  exit /b 1
)

"%JAVACMD%" %DEFAULT_JVM_OPTS% %JAVA_OPTS% %GRADLE_OPTS% -Dorg.gradle.appname=%APP_BASE_NAME% -classpath "%CLASSPATH%" org.gradle.wrapper.GradleWrapperMain %*
endlocal
