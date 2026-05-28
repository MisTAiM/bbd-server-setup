# ================================================================
#  BLACK BULLS DEN RSPS - Complete Setup
#  RuneLite-compatible private server
#  Run as Administrator in PowerShell
# ================================================================
$ErrorActionPreference = "Stop"

function Write-Step($m) { Write-Host "`n  >> $m" -ForegroundColor Cyan }
function Write-OK($m)   { Write-Host "  OK  $m" -ForegroundColor Green }
function Write-Info($m) { Write-Host "      $m" -ForegroundColor Gray }
function Write-Fail($m) { Write-Host "  XX  $m" -ForegroundColor Red; Read-Host "Press Enter"; exit 1 }

Clear-Host
Write-Host ""
Write-Host "  ============================================" -ForegroundColor DarkRed
Write-Host "   BLACK BULLS DEN RSPS - Setup" -ForegroundColor White
Write-Host "   RuneLite Private Server" -ForegroundColor DarkGray
Write-Host "  ============================================" -ForegroundColor DarkRed
Write-Host ""

$BaseDir    = "$env:USERPROFILE\bbd-rsps"
$ServerDir  = "$BaseDir\server"
$ClientDir  = "$BaseDir\client"
$ServerRepo = "https://github.com/MisTAiM/bbd-rsmod-server.git"
$ClientRepo = "https://github.com/MisTAiM/bbd-runelite-client.git"

New-Item -ItemType Directory -Force $BaseDir | Out-Null

# ── Check prerequisites ───────────────────────────────────────────
Write-Step "Checking prerequisites..."

$javaCmd = Get-Command java -ErrorAction SilentlyContinue
if (-not $javaCmd) { Write-Fail "Java not found. Install Java 17 from adoptium.net" }
Write-OK "Java: $($javaCmd.Source)"

$gitCmd = Get-Command git -ErrorAction SilentlyContinue
if (-not $gitCmd) { Write-Fail "Git not found. Install from git-scm.com" }
Write-OK "Git found"

# ── Clone server ──────────────────────────────────────────────────
Write-Step "Setting up BBD game server..."
if (Test-Path "$ServerDir\.git") {
    Write-OK "Server already cloned, pulling updates..."
    cd $ServerDir; git pull
} else {
    git clone $ServerRepo $ServerDir
    Write-OK "Server cloned"
}

# ── Clone client ──────────────────────────────────────────────────
Write-Step "Setting up BBD RuneLite client..."
if (Test-Path "$ClientDir\.git") {
    Write-OK "Client already cloned, pulling updates..."
    cd $ClientDir; git pull
} else {
    git clone $ClientRepo $ClientDir
    Write-OK "Client cloned"
}

# ── Build client ──────────────────────────────────────────────────
Write-Step "Building RuneLite client (5-10 minutes first time)..."
cd $ClientDir

# Set JAVA_HOME to Java 17 if multiple versions exist
$java17 = Get-Item "C:\Program Files\Eclipse Adoptium\jdk-17*\bin\java.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($java17) {
    $env:JAVA_HOME = Split-Path (Split-Path $java17.FullName)
    Write-Info "Using Java 17 at $env:JAVA_HOME"
}

cmd /c "gradlew.bat --no-daemon :runelite-client:build -x test 2>&1" | Select-String "BUILD|error:|FAIL" | Select-Object -Last 5
if ($LASTEXITCODE -ne 0) {
    Write-Host "  Build had issues - trying to run anyway..." -ForegroundColor Yellow
}

# ── Create launch scripts ─────────────────────────────────────────
Write-Step "Creating launch scripts..."

# Server launcher
$serverLaunch = @"
@echo off
cd /d "$ServerDir\bin"
echo Starting Black Bulls Den game server...
echo Server will run on port 43594
echo.
game.bat
pause
"@
$serverLaunch | Out-File -Encoding ascii "$BaseDir\START-SERVER.bat"

# Client launcher  
$clientLaunch = @"
@echo off
cd /d "$ClientDir"
echo Starting Black Bulls Den RuneLite client...
echo.
gradlew.bat --no-daemon :runelite-client:run --args="--rs=RSPS" 2>&1
pause
"@
$clientLaunch | Out-File -Encoding ascii "$BaseDir\START-CLIENT.bat"

# ── Create desktop shortcuts ──────────────────────────────────────
$WshShell = New-Object -ComObject WScript.Shell
$Desktop  = [System.Environment]::GetFolderPath("Desktop")

$sc = $WshShell.CreateShortcut("$Desktop\BBD Server.lnk")
$sc.TargetPath = "$BaseDir\START-SERVER.bat"
$sc.WorkingDirectory = "$ServerDir\bin"
$sc.WindowStyle = 1
$sc.Description = "Black Bulls Den RSPS Game Server"
$sc.Save()
Write-OK "Desktop shortcut: 'BBD Server'"

$sc2 = $WshShell.CreateShortcut("$Desktop\BBD RuneLite.lnk")
$sc2.TargetPath = "$BaseDir\START-CLIENT.bat"
$sc2.WorkingDirectory = $ClientDir
$sc2.WindowStyle = 1
$sc2.Description = "Black Bulls Den RuneLite Client"
$sc2.Save()
Write-OK "Desktop shortcut: 'BBD RuneLite'"

# ── Done ──────────────────────────────────────────────────────────
Write-Host ""
Write-Host "  ============================================" -ForegroundColor DarkGreen
Write-Host "   Setup Complete!" -ForegroundColor Green
Write-Host "  ============================================" -ForegroundColor DarkGreen
Write-Host ""
Write-Host "  HOW TO PLAY:" -ForegroundColor White
Write-Host "   1. Double-click 'BBD Server' on your desktop" -ForegroundColor Gray
Write-Host "   2. Wait for 'Server is now online' message" -ForegroundColor Gray
Write-Host "   3. Double-click 'BBD RuneLite' on your desktop" -ForegroundColor Gray
Write-Host "   4. In RuneLite: Config -> Private Server -> Enable" -ForegroundColor Gray
Write-Host "   5. RSA key and codebase are pre-configured" -ForegroundColor Gray
Write-Host "   6. Log in with any username/password" -ForegroundColor Gray
Write-Host ""
Write-Host "  Game port: 43594" -ForegroundColor DarkGray
Write-Host "  Server dir: $ServerDir" -ForegroundColor DarkGray
Write-Host "  Client dir: $ClientDir" -ForegroundColor DarkGray
Write-Host ""
