param(
  [switch]$SkipFlutterBuild,
  [switch]$RebuildZip
)

$ErrorActionPreference = "Stop"

$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$AppName = "ShapBill"
$AppExe = "shapbill.exe"
$AppVersion = "1.0.0+1"
$InstallerVersion = "1.0.0-1"
$NumericVersion = "1.0.0.1"
$ReleaseDir = Join-Path $Root "build\windows\x64\runner\Release"
$DownloadsDir = Join-Path $Root "distribution_portal\downloads"
$ZipPath = Join-Path $DownloadsDir "shapbill-$AppVersion-windows-x64.zip"
$InstallerPath = Join-Path $DownloadsDir "$AppName-Setup-$InstallerVersion.exe"
$InnoScript = Join-Path $Root "installer\windows\shapbill.iss"

function Find-InnoCompiler {
  $Command = Get-Command "iscc.exe" -ErrorAction SilentlyContinue
  if ($Command) {
    return $Command.Source
  }

  $Candidates = @(
    "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
    "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
    "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
  )

  foreach ($Candidate in $Candidates) {
    if ($Candidate -and (Test-Path -LiteralPath $Candidate)) {
      return $Candidate
    }
  }

  return $null
}

function Ensure-WindowsZip {
  New-Item -ItemType Directory -Force -Path $DownloadsDir | Out-Null

  if (-not (Test-Path -LiteralPath (Join-Path $ReleaseDir $AppExe))) {
    throw "Windows release build was not found at $ReleaseDir. Run flutter build windows --release first."
  }

  if ((Test-Path -LiteralPath $ZipPath) -and (-not $RebuildZip)) {
    return
  }

  if (Test-Path -LiteralPath $ZipPath) {
    Remove-Item -LiteralPath $ZipPath -Force
  }

  $ReleaseItems = Get-ChildItem -LiteralPath $ReleaseDir -Force
  Compress-Archive -Path $ReleaseItems.FullName -DestinationPath $ZipPath -CompressionLevel Optimal
}

function New-IExpressInstaller {
  $WorkDir = Join-Path $Root "build\installer\windows"
  $PayloadDir = Join-Path $WorkDir "payload"
  $SedPath = Join-Path $WorkDir "shapbill-iexpress.sed"
  $PayloadZipName = "shapbill-windows-x64.zip"
  $PayloadZipPath = Join-Path $PayloadDir $PayloadZipName

  if (Test-Path -LiteralPath $PayloadDir) {
    Remove-Item -LiteralPath $PayloadDir -Recurse -Force
  }

  New-Item -ItemType Directory -Force -Path $PayloadDir | Out-Null
  Copy-Item -LiteralPath $ZipPath -Destination $PayloadZipPath -Force

  $InstallScript = @'
$ErrorActionPreference = "Stop"

$AppName = "ShapBill"
$AppExe = "shapbill.exe"
$Publisher = "NelviusGrey Tech"
$Version = "1.0.0+1"
$InstallDir = Join-Path $env:LOCALAPPDATA "Programs\ShapBill"
$ZipPath = Join-Path $PSScriptRoot "shapbill-windows-x64.zip"
$StartMenuDir = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\ShapBill"
$DesktopDir = [Environment]::GetFolderPath("DesktopDirectory")
$UninstallKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ShapBill"

if (-not (Test-Path -LiteralPath $ZipPath)) {
  throw "Installer payload is missing: $ZipPath"
}

Get-Process -Name "shapbill" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

$LocalPrograms = Join-Path $env:LOCALAPPDATA "Programs"
New-Item -ItemType Directory -Force -Path $LocalPrograms | Out-Null

if (Test-Path -LiteralPath $InstallDir) {
  Remove-Item -LiteralPath $InstallDir -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
Expand-Archive -LiteralPath $ZipPath -DestinationPath $InstallDir -Force

$ExePath = Join-Path $InstallDir $AppExe
if (-not (Test-Path -LiteralPath $ExePath)) {
  throw "ShapBill executable was not installed correctly."
}

$UninstallScriptPath = Join-Path $InstallDir "uninstall.ps1"
$UninstallScript = @"
`$ErrorActionPreference = "SilentlyContinue"
`$AppName = "ShapBill"
`$InstallDir = Split-Path -Parent `$MyInvocation.MyCommand.Path
`$StartMenuDir = Join-Path `$env:APPDATA "Microsoft\Windows\Start Menu\Programs\ShapBill"
`$DesktopDir = [Environment]::GetFolderPath("DesktopDirectory")
`$UninstallKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ShapBill"

Get-Process -Name "shapbill" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Remove-Item -LiteralPath (Join-Path `$DesktopDir "ShapBill.lnk") -Force -ErrorAction SilentlyContinue
Remove-Item -LiteralPath `$StartMenuDir -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -LiteralPath `$UninstallKey -Recurse -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 300
Remove-Item -LiteralPath `$InstallDir -Recurse -Force -ErrorAction SilentlyContinue
"@
Set-Content -LiteralPath $UninstallScriptPath -Value $UninstallScript -Encoding UTF8

New-Item -ItemType Directory -Force -Path $StartMenuDir | Out-Null
$Shell = New-Object -ComObject WScript.Shell

$StartShortcut = $Shell.CreateShortcut((Join-Path $StartMenuDir "ShapBill.lnk"))
$StartShortcut.TargetPath = $ExePath
$StartShortcut.WorkingDirectory = $InstallDir
$StartShortcut.IconLocation = "$ExePath,0"
$StartShortcut.Save()

$UninstallShortcut = $Shell.CreateShortcut((Join-Path $StartMenuDir "Uninstall ShapBill.lnk"))
$UninstallShortcut.TargetPath = "powershell.exe"
$UninstallShortcut.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$UninstallScriptPath`""
$UninstallShortcut.WorkingDirectory = $InstallDir
$UninstallShortcut.IconLocation = "$ExePath,0"
$UninstallShortcut.Save()

$DesktopShortcut = $Shell.CreateShortcut((Join-Path $DesktopDir "ShapBill.lnk"))
$DesktopShortcut.TargetPath = $ExePath
$DesktopShortcut.WorkingDirectory = $InstallDir
$DesktopShortcut.IconLocation = "$ExePath,0"
$DesktopShortcut.Save()

New-Item -Path $UninstallKey -Force | Out-Null
New-ItemProperty -Path $UninstallKey -Name "DisplayName" -Value $AppName -PropertyType String -Force | Out-Null
New-ItemProperty -Path $UninstallKey -Name "DisplayVersion" -Value $Version -PropertyType String -Force | Out-Null
New-ItemProperty -Path $UninstallKey -Name "Publisher" -Value $Publisher -PropertyType String -Force | Out-Null
New-ItemProperty -Path $UninstallKey -Name "InstallLocation" -Value $InstallDir -PropertyType String -Force | Out-Null
New-ItemProperty -Path $UninstallKey -Name "DisplayIcon" -Value $ExePath -PropertyType String -Force | Out-Null
New-ItemProperty -Path $UninstallKey -Name "UninstallString" -Value "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$UninstallScriptPath`"" -PropertyType String -Force | Out-Null
New-ItemProperty -Path $UninstallKey -Name "NoModify" -Value 1 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $UninstallKey -Name "NoRepair" -Value 1 -PropertyType DWord -Force | Out-Null

Start-Process -FilePath $ExePath -WorkingDirectory $InstallDir
'@

  Set-Content -LiteralPath (Join-Path $PayloadDir "install.ps1") -Value $InstallScript -Encoding UTF8

  if (Test-Path -LiteralPath $InstallerPath) {
    Remove-Item -LiteralPath $InstallerPath -Force
  }

  $Sed = @"
[Version]
Class=IEXPRESS
SEDVersion=3
[Options]
PackagePurpose=InstallApp
ShowInstallProgramWindow=0
HideExtractAnimation=1
UseLongFileName=1
InsideCompressed=0
CAB_FixedSize=0
CAB_ResvCodeSigning=0
RebootMode=N
InstallPrompt=
DisplayLicense=
FinishMessage=ShapBill has been installed.
TargetName=$InstallerPath
FriendlyName=ShapBill Setup
AppLaunched=powershell.exe -NoProfile -ExecutionPolicy Bypass -File install.ps1
PostInstallCmd=<None>
AdminQuietInstCmd=powershell.exe -NoProfile -ExecutionPolicy Bypass -File install.ps1
UserQuietInstCmd=powershell.exe -NoProfile -ExecutionPolicy Bypass -File install.ps1
SourceFiles=SourceFiles
[SourceFiles]
SourceFiles0=$PayloadDir\
[SourceFiles0]
%FILE0%=
%FILE1%=
[Strings]
FILE0="install.ps1"
FILE1="$PayloadZipName"
"@

  New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null
  Set-Content -LiteralPath $SedPath -Value $Sed -Encoding ASCII

  $IExpress = (Get-Command "iexpress.exe" -ErrorAction SilentlyContinue).Source
  if (-not $IExpress) {
    throw "Inno Setup was not found and iexpress.exe is unavailable. Install Inno Setup 6, then rerun this script."
  }

  $IExpressProcess = Start-Process -FilePath $IExpress -ArgumentList @("/N", $SedPath) -Wait -PassThru -WindowStyle Hidden
  $IExpressExitCode = $IExpressProcess.ExitCode
  $Deadline = (Get-Date).AddSeconds(60)
  while ((-not (Test-Path -LiteralPath $InstallerPath)) -and ((Get-Date) -lt $Deadline)) {
    Start-Sleep -Milliseconds 250
  }

  if (-not (Test-Path -LiteralPath $InstallerPath)) {
    throw "IExpress failed with exit code $IExpressExitCode."
  }

  if (($null -ne $IExpressExitCode) -and ($IExpressExitCode -ne 0)) {
    Write-Warning "IExpress returned exit code $IExpressExitCode, but the installer file was created."
  }
}

if (-not $SkipFlutterBuild) {
  Push-Location $Root
  try {
    & flutter build windows --release
    if ($LASTEXITCODE -ne 0) {
      throw "flutter build windows --release failed with exit code $LASTEXITCODE."
    }
  } finally {
    Pop-Location
  }
}

Ensure-WindowsZip

$InnoCompiler = Find-InnoCompiler
if ($InnoCompiler) {
  & $InnoCompiler `
    "/DMyAppVersion=$AppVersion" `
    "/DMyNumericVersion=$NumericVersion" `
    "/DMyOutputDir=$DownloadsDir" `
    "/DMyOutputBaseFilename=$AppName-Setup-$InstallerVersion" `
    $InnoScript

  if ($LASTEXITCODE -ne 0) {
    throw "Inno Setup failed with exit code $LASTEXITCODE."
  }
} else {
  Write-Host "Inno Setup 6 was not found. Building a no-admin IExpress installer fallback."
  New-IExpressInstaller
}

if (-not (Test-Path -LiteralPath $InstallerPath)) {
  throw "Installer was not created at $InstallerPath."
}

$SizeMb = [math]::Round((Get-Item -LiteralPath $InstallerPath).Length / 1MB, 1)
Write-Host "Created $InstallerPath ($SizeMb MB)"
