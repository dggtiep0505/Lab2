param(
    [string]$ProjectDir = ".\my-devops-app"
)

$ErrorActionPreference = "Stop"
$StartTime = Get-Date

function Write-Utf8NoBom {
    param([string]$Path, [string]$Content)
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  DEVOPS AUTO-SETUP ENVIRONMENT SCRIPT" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Check toolchain
Write-Host "[1/5] Checking required DevOps tools..." -ForegroundColor Yellow
$vsCodeBin = "E:\Down app thì ném vào đây\Microsoft VS Code\bin"
if (-not (Get-Command code -ErrorAction SilentlyContinue) -and (Test-Path "$vsCodeBin\code.cmd")) {
    $env:PATH = "$env:PATH;$vsCodeBin"
}

foreach ($tool in @("git", "node", "npm", "docker")) {
    if (Get-Command $tool -ErrorAction SilentlyContinue) {
        $ver = (& $tool --version | Select-Object -First 1)
        Write-Host ("  [OK]   {0,-8} -> {1}" -f $tool, $ver) -ForegroundColor Green
    } else {
        Write-Host ("  [MISS] {0,-8} -> Please install {0}" -f $tool) -ForegroundColor Red
        exit 1
    }
}

if (Get-Command code -ErrorAction SilentlyContinue) {
    $codeVer = (code --version | Select-Object -First 1)
    Write-Host ("  [OK]   {0,-8} -> {1}" -f "code", $codeVer) -ForegroundColor Green
}

# 2. Create project directories
$FullProjectDir = [System.IO.Path]::GetFullPath((Join-Path (Get-Location) $ProjectDir))
Write-Host "`n[2/5] Creating standardized project structure at '$ProjectDir'..." -ForegroundColor Yellow
foreach ($sub in @("src", "tests", "docs", "config", "scripts")) {
    New-Item -ItemType Directory -Force -Path (Join-Path $FullProjectDir $sub) | Out-Null
}

# 3. Create starter files
Write-Host "[3/5] Generating starter files and configs..." -ForegroundColor Yellow

Write-Utf8NoBom (Join-Path $FullProjectDir ".gitignore") @'
node_modules/
.env
*.log
dist/
coverage/
'@

Write-Utf8NoBom (Join-Path $FullProjectDir ".env.example") @'
PORT=3000
NODE_ENV=development
APP_NAME=my-devops-app
'@

Write-Utf8NoBom (Join-Path $FullProjectDir "config\app.config.json") @'
{
  "port": 3000,
  "environment": "development",
  "logLevel": "info"
}
'@

Write-Utf8NoBom (Join-Path $FullProjectDir "src\index.js") @'
const http = require('http');
const config = require('../config/app.config.json');

const PORT = process.env.PORT || config.port || 3000;

const server = http.createServer((req, res) => {
  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({
    status: 'ok',
    app: 'my-devops-app',
    node: process.version,
    timestamp: new Date().toISOString()
  }));
});

if (require.main === module) {
  server.listen(PORT, () => {
    console.log(`Server listening on port ${PORT}`);
  });
}

module.exports = server;
'@

Write-Utf8NoBom (Join-Path $FullProjectDir "tests\health.test.js") @'
const assert = require('assert');
const server = require('../src/index');

assert.strictEqual(typeof server.listen, 'function', 'Server should export an HTTP server');
console.log('Health check test passed!');
'@

Write-Utf8NoBom (Join-Path $FullProjectDir "docs\README.md") @'
# Project Documentation

Dự án được khởi tạo tự động bằng `setup-dev-env.ps1` (DevOps Lab 2 - Automation).

## Quick Start
1. `npm test`
2. `npm start`
'@

Write-Utf8NoBom (Join-Path $FullProjectDir "package.json") @'
{
  "name": "my-devops-app",
  "version": "1.0.0",
  "description": "Auto-scaffolded project from DevOps Lab 2 setup script",
  "main": "src/index.js",
  "scripts": {
    "start": "node src/index.js",
    "test": "node tests/health.test.js"
  }
}
'@

# 4. Initialize Git
Write-Host "[4/5] Initializing Git repository..." -ForegroundColor Yellow
if (-not (Test-Path (Join-Path $FullProjectDir ".git"))) {
    git -C $FullProjectDir init -q
    Write-Host "  -> Git initialized in $ProjectDir"
} else {
    Write-Host "  -> Git repository already exists"
}

# 5. Verification test
Write-Host "[5/5] Running verification test..." -ForegroundColor Yellow
Push-Location $FullProjectDir
try {
    npm test
    if ($LASTEXITCODE -ne 0) { throw "npm test failed with exit code $LASTEXITCODE" }
} finally {
    Pop-Location
}

$Elapsed = [math]::Round(((Get-Date) - $StartTime).TotalSeconds, 2)
Write-Host "`n==========================================" -ForegroundColor Green
Write-Host "  SETUP COMPLETED IN ${Elapsed}s!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Get-ChildItem -Path $FullProjectDir -Recurse -Depth 2 | Where-Object { $_.FullName -notmatch "\\.git" } | Select-Object -ExpandProperty FullName
