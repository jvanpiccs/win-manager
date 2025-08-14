param(
    [ValidateSet('Debug','Release')]
    [string]$Configuration = 'Release',

    [ValidateSet('win-x64','win-x86','win-arm64')]
    [string]$Runtime = 'win-x64',

    [switch]$SelfContained,
    [switch]$Clean
)

$ErrorActionPreference = 'Stop'

function Exec($cmd, $args) {
    Write-Host "==> $cmd $args"
    & $cmd @args
}

# Ensure we're at the repo root (where the .sln lives)
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

if ($Clean) {
    Write-Host 'Cleaning bin/obj...'
    Get-ChildItem -Recurse -Force -Include bin,obj src | Where-Object { $_.PSIsContainer } | ForEach-Object {
        if (Test-Path $_.FullName) { Remove-Item $_.FullName -Recurse -Force -ErrorAction SilentlyContinue }
    }
}

# Verify dotnet
try {
    $dotnet = (Get-Command dotnet -ErrorAction Stop).Source
    Write-Host "Using dotnet: $dotnet"
} catch {
    Write-Error 'dotnet SDK not found. Install from https://dotnet.microsoft.com/download'
    exit 1
}

$proj = Join-Path $Root 'src/WinKeyRemap/WinKeyRemap.csproj'

# Build
Exec 'dotnet' @('build', 'win-manager.sln', '-c', $Configuration)

# Publish framework-dependent single-file
$fdepsArgs = @('publish', $proj, '-c', $Configuration, '-r', $Runtime,
    '-p:PublishSingleFile=true', '-p:DebugType=none', '-p:TrimMode=partial')
if ($PSBoundParameters.ContainsKey('SelfContained') -and $SelfContained) {
    # Also publish self-contained variant
    $scArgs = $fdepsArgs + '-p:SelfContained=true'
    Exec 'dotnet' $scArgs
} else {
    Exec 'dotnet' $fdepsArgs
}

# Locate outputs
$tfm = 'net8.0-windows'
$pubRoot = Join-Path $Root "src/WinKeyRemap/bin/$Configuration/$tfm/$Runtime/publish"

if (-not (Test-Path $pubRoot)) {
    Write-Warning "Publish output not found at $pubRoot"
} else {
    $exe = Get-ChildItem -Path $pubRoot -Filter '*.exe' | Select-Object -First 1
    if ($exe) {
        Write-Host "Published: $($exe.FullName)"
    } else {
        Write-Host "Publish folder: $pubRoot"
    }
}

Write-Host 'Done.'
