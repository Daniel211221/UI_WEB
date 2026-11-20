# Technomous Web Java Starter (Smart Tomcat 11)
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "Khoi dong Technomous Web Java (Tomcat 11) tren cong 8080..." -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ScriptDir

$JavaBin = "C:\Program Files\Java\jdk-25\bin\java.exe"
if (-not (Test-Path $JavaBin)) {
    $JavaBin = "java"
}

$CatHome = "C:\tools\apache-tomcat-11.0.27"
$CatBase = "C:\Users\learn\.SmartTomcat\UI_WEB\UI_WEB"

$env:DB_USER = if ($env:DB_USER) { $env:DB_USER } else { "technomous_app" }
if (-not $env:DB_PASSWORD) {
    Write-Host "====================================================" -ForegroundColor Yellow
    Write-Host "[THONG BAO] Chua thiet lap bien moi truong DB_PASSWORD." -ForegroundColor Yellow
    $securePwd = Read-Host "Vui long nhap mat khau CSDL (Technomous_DB)" -AsSecureString
    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePwd)
    $env:DB_PASSWORD = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($BSTR)
}
if (-not $env:DB_PASSWORD) {
    Write-Host "[LOI] Mat khau CSDL khong duoc de trong!" -ForegroundColor Red
    exit 1
}
$env:DB_URL = "jdbc:sqlserver://localhost:1433;databaseName=Technomous_DB;encrypt=false;"
$env:ML_SERVICE_ENABLED = "true"
$env:ML_SERVICE_URL = "http://localhost:8000"
$env:ML_SERVICE_BASE_URL = "http://localhost:8000"

$cp = "$CatHome\bin\bootstrap.jar;$CatHome\bin\tomcat-juli.jar"

& $JavaBin `
    "--add-opens=java.base/java.lang=ALL-UNNAMED" `
    "--add-opens=java.base/java.io=ALL-UNNAMED" `
    "--add-opens=java.base/java.util=ALL-UNNAMED" `
    "--add-opens=java.base/java.util.concurrent=ALL-UNNAMED" `
    "--add-opens=java.rmi/sun.rmi.transport=ALL-UNNAMED" `
    "-Dcatalina.home=$CatHome" `
    "-Dcatalina.base=$CatBase" `
    "-Djava.io.tmpdir=$CatBase\temp" `
    "-Djava.util.logging.config.file=$CatBase\conf\logging.properties" `
    "-Djava.util.logging.manager=org.apache.juli.ClassLoaderLogManager" `
    "-Dfile.encoding=UTF-8" `
    "-Dsun.stdout.encoding=UTF-8" `
    "-Dsun.stderr.encoding=UTF-8" `
    "-Dml.service.enabled=true" `
    "-Dml.service.url=$env:ML_SERVICE_URL" `
    "-DDB_USER=$env:DB_USER" `
    "-DDB_PASSWORD=$env:DB_PASSWORD" `
    "-cp" $cp `
    "org.apache.catalina.startup.Bootstrap" "start"
