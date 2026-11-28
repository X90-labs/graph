<#
.SYNOPSIS
  Reports whether the toolchain for a Graph component is installed on Windows.
  It changes nothing. Linux and macOS use check-environment.sh instead.
.PARAMETER Component
  desktop-windows (default), web, api, engine, ai, infra, or all.
#>
param(
  [ValidateSet('all', 'web', 'api', 'engine', 'ai', 'desktop-windows', 'infra')]
  [string]$Component = 'desktop-windows'
)

$script:Failed = $false

function Test-Tool {
  param([string]$Name, [string[]]$Arguments = @('--version'))
  $command = Get-Command $Name -ErrorAction SilentlyContinue
  if (-not $command) {
    Write-Error "Missing: $Name" -ErrorAction Continue
    $script:Failed = $true
    return
  }
  Write-Host "`n$($command.Source)"
  & $Name @Arguments
  if ($LASTEXITCODE -ne 0) {
    Write-Error "Check failed: $Name" -ErrorAction Continue
    $script:Failed = $true
  }
}

function Test-DesktopWindows {
  Test-Tool 'rustup'
  Test-Tool 'rustc' @('-vV')
  Test-Tool 'cargo'
  Test-Tool 'cmake'
  # The toolchain must target MSVC, not GNU.
  $host_line = (rustc -vV 2>$null | Select-String 'host:').ToString()
  if ($host_line -notmatch 'windows-msvc') {
    Write-Error "Rust host is not an MSVC target: $host_line" -ErrorAction Continue
    $script:Failed = $true
  }
  # Visual Studio Build Tools with the C++ workload and a Windows SDK.
  $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
  if (Test-Path $vswhere) {
    $vc = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    if ($vc) { Write-Host "`nMSVC C++ tools: $vc" } else {
      Write-Error 'Visual Studio C++ build tools (Desktop development with C++) not found' -ErrorAction Continue
      $script:Failed = $true
    }
  } else {
    Write-Error 'vswhere.exe not found: install Visual Studio 2022 Build Tools' -ErrorAction Continue
    $script:Failed = $true
  }
  $sdk = Join-Path ${env:ProgramFiles(x86)} 'Windows Kits\10\Include'
  if ((Test-Path $sdk) -and (Get-ChildItem $sdk -Directory)) {
    Write-Host "Windows SDK: $((Get-ChildItem $sdk -Directory | Select-Object -Last 1).Name)"
  } else {
    Write-Error "Windows 10/11 SDK not found under $sdk" -ErrorAction Continue
    $script:Failed = $true
  }
}

switch ($Component) {
  'web' { Test-Tool 'bun' }
  'api' { Test-Tool 'bun' }
  'engine' { Test-Tool 'go' @('version') }
  'ai' { Test-Tool 'uv' }
  'desktop-windows' { Test-DesktopWindows }
  'infra' { Test-Tool 'docker' @('compose', 'version'); Test-Tool 'docker' @('version') }
  'all' {
    Test-Tool 'git'
    Test-Tool 'bun'
    Test-Tool 'go' @('version')
    Test-Tool 'uv'
    Test-DesktopWindows
    Test-Tool 'docker' @('compose', 'version')
  }
}

if ($script:Failed) { exit 1 }
