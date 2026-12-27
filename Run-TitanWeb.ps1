param()

$ErrorActionPreference = 'Stop'
$nodeVersion = '24.24.0'
$nodeSha256 = '97cde0e6f2bfc44422cdb37ea507ca06f257b8bd70852ee532d44684e46561fc'
$runtimeRoot = Join-Path $env:LOCALAPPDATA 'TitanBrowser/runtime'
$nodeDir = Join-Path $runtimeRoot $nodeVersion
$nodeExe = Join-Path $nodeDir "node-v$nodeVersion-win-x64/node.exe"
$npmCmd = Join-Path (Split-Path $nodeExe) 'npm.cmd'

function Get-NodeMajorVersion([string]$Executable) {
    try {
        $v = & $Executable --version 2>$null
        $major = $v.TrimStart('v').Split('.')[0]
        return [int]$major
    } catch { return 0 }
}

$systemNode = Get-Command node.exe -ErrorAction SilentlyContinue
if ($systemNode -and (Get-NodeMajorVersion $systemNode.Source) -ge 20) {
    $nodeExe = $systemNode.Source
    $npmCmd = Join-Path (Split-Path $nodeExe) 'npm.cmd'
}
elseif (-not (Test-Path -LiteralPath $nodeExe)) {
    New-Item -ItemType Directory -Force -Path $runtimeRoot | Out-Null
    $zipPath = Join-Path $runtimeRoot "node-v$nodeVersion-win-x64.zip"
    $url = "https://nodejs.org/dist/v$nodeVersion/node-v$nodeVersion-win-x64.zip"
    Write-Host "Downloading Node.js $nodeVersion for this project..."
    Invoke-WebRequest -Uri $url -OutFile $zipPath
    $actualHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actualHash -ne $nodeSha256) {
        Remove-Item -LiteralPath $zipPath -Force -ErrorAction SilentlyContinue
        throw 'The Node.js download checksum did not match. The archive was not extracted.'
    }
    Expand-Archive -LiteralPath $zipPath -DestinationPath $nodeDir -Force
}

if (-not (Test-Path -LiteralPath $nodeExe)) { throw "Node.js was not found at $nodeExe" }
if (-not (Test-Path -LiteralPath $npmCmd)) { throw "npm was not found at $npmCmd" }

$env:PATH = "$(Split-Path $nodeExe);$env:PATH"; Set-Location -LiteralPath $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $PSScriptRoot 'node_modules/typescript'))) {
    Write-Host 'Installing the project packages locally...'
    & $npmCmd install
    if ($LASTEXITCODE -ne 0) { throw 'npm install failed. Check your internet connection and try again.' }
}

Write-Host 'Starting the TypeScript browser demo...'
& $npmCmd run dev:web
exit $LASTEXITCODE
