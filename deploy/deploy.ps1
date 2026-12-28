# 茶语时光（tea-shop）一键部署脚本：Windows PowerShell 5.1 / 7
# 用法：
#   $env:JAVA_HOME     = "D:\JDK\jdk-8"
#   $env:CATALINA_HOME = "D:\tomcat9\apache-tomcat-9.0.121-windows-x64\apache-tomcat-9.0.121"
#   .\deploy\deploy.ps1 -War .\target\tea-shop.war
param(
    [string]$War = "target\tea-shop.war",
    [int]$Port = 8080,
    [string]$Context = "tea-shop",
    [int]$TimeoutSeconds = 60
)

$ErrorActionPreference = "Stop"

if (-not $env:CATALINA_HOME) { throw "请先设置 CATALINA_HOME（Tomcat 9 根目录）" }
if (-not $env:JAVA_HOME)     { throw "请先设置 JAVA_HOME（JDK 8 根目录）" }
if (-not (Test-Path $War))   { throw "找不到 war：$War，请先执行 mvn -B clean package -DskipTests" }

$warPath = (Resolve-Path $War).Path
$catalina = (Resolve-Path $env:CATALINA_HOME).Path
$startup  = Join-Path $catalina "bin\startup.bat"
$shutdown = Join-Path $catalina "bin\shutdown.bat"
if (-not (Test-Path $startup)) { throw "CATALINA_HOME 不合法，缺少 $startup" }

Write-Host "[1/5] 停止已有 Tomcat..." -ForegroundColor Cyan
if (Test-Path $shutdown) {
    & $shutdown 2>$null | Out-Null
    Start-Sleep -Seconds 4
}

Write-Host "[2/5] 清理旧解压目录 webapps\$Context ..." -ForegroundColor Cyan
$webapps = Join-Path $catalina "webapps"
$exploded = Join-Path $webapps $Context
if (Test-Path $exploded) { Remove-Item $exploded -Recurse -Force }
$workDir = Join-Path $catalina "work\Catalina\localhost\$Context"
if (Test-Path $workDir) { Remove-Item $workDir -Recurse -Force }

Write-Host "[3/5] 投放 war 到 webapps ..." -ForegroundColor Cyan
Copy-Item $warPath (Join-Path $webapps "$Context.war") -Force

Write-Host "[4/5] 启动 Tomcat ..." -ForegroundColor Cyan
& $startup 2>$null | Out-Null

Write-Host "[5/5] 轮询健康检查 http://localhost:$Port/$Context/order.action ..." -ForegroundColor Cyan
$url = "http://localhost:$Port/$Context/order.action"
$ok = $false
$deadline = (Get-Date).AddSeconds($TimeoutSeconds)
while ((Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 2
    try {
        $resp = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 5
        if ($resp.StatusCode -eq 200 -and $resp.Content -like "*茶语时光*") {
            $ok = $true
            break
        }
    } catch { }
}

if ($ok) {
    Write-Host "部署成功：$url" -ForegroundColor Green
    Write-Host "登录入口：http://localhost:$Port/$Context/login.action （管理员 admin / admin123；会员 13800000001 / 123456）"
    exit 0
}

Write-Host "部署失败：$TimeoutSeconds 秒内未通过健康检查。" -ForegroundColor Red
Write-Host "请查看日志：$catalina\logs\catalina.*.log 与 localhost.*.log"
Write-Host "常见原因见 DEPLOY.md 第 6 节（端口占用 / 404 / Tomcat 10 / data 目录不可写）。"
exit 1
