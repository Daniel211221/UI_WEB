@echo off
title Technomous Web Java (Tomcat 11)
echo ====================================================
echo Khoi dong Technomous Web Java (Tomcat 11) tren cong 8080...
echo ====================================================

cd /d "%~dp0"

if not defined DB_USER set DB_USER=technomous_app
if not defined DB_PASSWORD (
    echo ====================================================
    echo [THONG BAO] Chua thiet lap bien moi truong DB_PASSWORD.
    set /p DB_PASSWORD="Vui long nhap mat khau CSDL (Technomous_DB): "
)
if not defined DB_PASSWORD (
    echo [LOI] Mat khau CSDL khong duoc de trong!
    pause
    exit /b 1
)
set DB_URL=jdbc:sqlserver://localhost:1433;databaseName=Technomous_DB;encrypt=false;
set ML_SERVICE_ENABLED=true
set ML_SERVICE_URL=http://localhost:8000
set ML_SERVICE_BASE_URL=http://localhost:8000

set JAVA_BIN=C:\Program Files\Java\jdk-25\bin\java.exe
if not exist "%JAVA_BIN%" set JAVA_BIN=java

set CAT_HOME=C:\tools\apache-tomcat-11.0.27
set CAT_BASE=C:\Users\learn\.SmartTomcat\UI_WEB\UI_WEB
set CP=%CAT_HOME%\bin\bootstrap.jar;%CAT_HOME%\bin\tomcat-juli.jar

"%JAVA_BIN%" ^
  --add-opens=java.base/java.lang=ALL-UNNAMED ^
  --add-opens=java.base/java.io=ALL-UNNAMED ^
  --add-opens=java.base/java.util=ALL-UNNAMED ^
  --add-opens=java.base/java.util.concurrent=ALL-UNNAMED ^
  --add-opens=java.rmi/sun.rmi.transport=ALL-UNNAMED ^
  -Dcatalina.home=%CAT_HOME% ^
  -Dcatalina.base=%CAT_BASE% ^
  -Djava.io.tmpdir=%CAT_BASE%\temp ^
  -Djava.util.logging.config.file=%CAT_BASE%\conf\logging.properties ^
  -Djava.util.logging.manager=org.apache.juli.ClassLoaderLogManager ^
  -Dfile.encoding=UTF-8 ^
  -Dsun.stdout.encoding=UTF-8 ^
  -Dsun.stderr.encoding=UTF-8 ^
  -Dml.service.enabled=true ^
  -Dml.service.url=%ML_SERVICE_URL% ^
  -DDB_USER=%DB_USER% ^
  -DDB_PASSWORD=%DB_PASSWORD% ^
  -cp "%CP%" ^
  org.apache.catalina.startup.Bootstrap start
pause
