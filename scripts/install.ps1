$ErrorActionPreference = "Stop"

$AppName = "chikoo-skills"
$RepoSlug = if ($env:REPO_SLUG) { $env:REPO_SLUG } else { "chikoo-skills/chikoo-skills" }
$Version = if ($env:VERSION) { $env:VERSION } else { "latest" }
$InstallDir = if ($env:INSTALL_DIR) { $env:INSTALL_DIR } else { "$HOME\.local\bin" }

if ($IsWindows) {
  throw "Windows native install is not packaged yet. Use WSL, Homebrew on macOS/Linux, or apt on Linux."
}

if ($Version -eq "latest") {
  $Latest = Invoke-RestMethod -Uri "https://api.github.com/repos/$RepoSlug/releases/latest"
  $Version = $Latest.tag_name
}

if (-not $Version) {
  throw "Could not resolve release version"
}

$VerNoV = $Version.TrimStart("v")
$Arch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString().ToLower()
switch ($Arch) {
  "x64" { $Arch = "amd64" }
  "arm64" { $Arch = "arm64" }
  default { throw "Unsupported architecture: $Arch" }
}

$Os = if ($IsMacOS) { "darwin" } elseif ($IsLinux) { "linux" } else { throw "Unsupported platform" }
$Asset = "${AppName}_${VerNoV}_${Os}_${Arch}.tar.gz"
$BaseUrl = "https://github.com/$RepoSlug/releases/download/$Version"

$TempDir = New-Item -ItemType Directory -Path ([System.IO.Path]::GetTempPath()) -Name ("${AppName}-" + [guid]::NewGuid().ToString())
try {
  $TarPath = Join-Path $TempDir.FullName $Asset
  $ChecksumsPath = Join-Path $TempDir.FullName "checksums.txt"

  Invoke-WebRequest -Uri "$BaseUrl/$Asset" -OutFile $TarPath
  Invoke-WebRequest -Uri "$BaseUrl/checksums.txt" -OutFile $ChecksumsPath

  $Expected = (Select-String -Path $ChecksumsPath -Pattern [regex]::Escape($Asset)).ToString().Split(" ")[0]
  $Actual = (Get-FileHash -Path $TarPath -Algorithm SHA256).Hash.ToLower()
  if ($Expected.ToLower() -ne $Actual) {
    throw "Checksum mismatch for $Asset"
  }

  New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
  tar -xzf $TarPath -C $TempDir.FullName

  $ExePath = Join-Path $InstallDir $AppName
  Copy-Item -Path (Join-Path $TempDir.FullName $AppName) -Destination $ExePath -Force

  Write-Host "Installed $AppName $Version to $ExePath"
  Write-Host "Ensure $InstallDir is in PATH."
}
finally {
  Remove-Item -Path $TempDir.FullName -Recurse -Force -ErrorAction SilentlyContinue
}
