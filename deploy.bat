@echo off
chcp 65001 >nul
cd /d "%~dp0"
if defined TOMCAT_HOME (
  set "TOMCAT=%TOMCAT_HOME%"
) else (
  set "TOMCAT=D:\apache-tomcat-9.0.121"
)
set DEST=%TOMCAT%\webapps\pdl

echo ============================================
echo   Build + Deploy  (编译 + 部署)
echo ============================================

call "%~dp0build.bat" nopause
if errorlevel 1 (
  if not "%1"=="nopause" pause
  exit /b 1
)

if not exist "%TOMCAT%\webapps" (
  echo [ERROR] Tomcat webapps not found: %TOMCAT%
  if not "%1"=="nopause" pause
  exit /b 1
)

echo.
echo Deploying to %DEST%
if not exist "%DEST%" mkdir "%DEST%"
xcopy "web\*" "%DEST%\" /E /I /Y /Q >nul

if not exist "%DEST%\index.jsp" (
  echo [FAILED] copy failed, check TOMCAT path
  if not "%1"=="nopause" pause
  exit /b 1
)

echo.
echo [OK] deployed
echo      front : http://localhost:8080/pdl/
echo      admin : http://localhost:8080/pdl/admin/login.jsp
echo.
echo If pages look unchanged, Tomcat cached the JSP - restart Tomcat.
if not "%1"=="nopause" pause
