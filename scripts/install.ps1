# Instalador oficial de RT+ para Windows (https://rtplus.dev)
# Uso: irm https://releases.rtplus.dev/install.ps1 | iex

$ErrorActionPreference = "Stop"

$BaseUrl = if ($env:RTPLUS_RELEASES_URL) { $env:RTPLUS_RELEASES_URL } else { "https://releases.rtplus.dev" }
$InstallDir = if ($env:RTPLUS_INSTALL_DIR) { $env:RTPLUS_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA "rtplus\bin" }
$Version = $env:RTPLUS_VERSION

if (-not $Version) {
    $Version = (Invoke-RestMethod -Uri "$BaseUrl/latest").ToString().Trim()
}

if (-not $Version) {
    throw "No se pudo determinar la última versión de RT+."
}

$Arch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()
if ($Arch -ne "X64") {
    throw "Arquitectura '$Arch' sin binario precompilado todavía. Compila desde fuente con Cargo (https://rtplus.dev/docs/inicio)."
}

$Target = "x86_64-pc-windows-msvc"
$Archive = "rtplus-$Version-$Target.zip"
$ArchiveUrl = "$BaseUrl/v$Version/$Archive"
$SumsUrl = "$BaseUrl/v$Version/SHA256SUMS"

$TmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("rtplus-install-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $TmpDir | Out-Null

try {
    $ArchivePath = Join-Path $TmpDir $Archive
    $SumsPath = Join-Path $TmpDir "SHA256SUMS"

    Write-Host "==> Descargando RT+ v$Version ($Target)..."
    try {
        Invoke-WebRequest -Uri $ArchiveUrl -OutFile $ArchivePath -UseBasicParsing
        Invoke-WebRequest -Uri $SumsUrl -OutFile $SumsPath -UseBasicParsing
    } catch {
        throw "El binario nativo de Windows ($Archive) aún no está disponible en $BaseUrl. Usa WSL (`curl -fsSL $BaseUrl/install.sh | sh`) o compila con `cargo install --path .`."
    }

    $ExpectedLine = Get-Content $SumsPath | Where-Object { $_ -match [regex]::Escape($Archive) } | Select-Object -First 1
    if (-not $ExpectedLine) {
        throw "No se encontró suma SHA-256 para $Archive en SHA256SUMS."
    }
    $ExpectedHash = ($ExpectedLine -split "\s+")[0].ToLowerInvariant()
    $ActualHash = (Get-FileHash -Path $ArchivePath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($ExpectedHash -ne $ActualHash) {
        throw "Falló la verificación SHA-256 ($ExpectedHash != $ActualHash)."
    }

    Expand-Archive -Path $ArchivePath -DestinationPath $TmpDir -Force
    $ExeSrc = Join-Path $TmpDir "rtplus.exe"
    if (-not (Test-Path $ExeSrc)) {
        throw "El paquete no contiene rtplus.exe."
    }

    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    $ExeDst = Join-Path $InstallDir "rtplus.exe"
    Copy-Item -Path $ExeSrc -Destination $ExeDst -Force

    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if (-not $UserPath) { $UserPath = "" }
    if (($UserPath -split ";") -notcontains $InstallDir) {
        $NewPath = if ($UserPath.Trim()) { "$UserPath;$InstallDir" } else { $InstallDir }
        [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
        $env:Path = "$env:Path;$InstallDir"
        Write-Host "==> Añadido $InstallDir al PATH de usuario (reinicia tu terminal si es necesario)."
    }

    Write-Host "==> Instalado en $ExeDst"
    & $ExeDst --version
} finally {
    if (Test-Path $TmpDir) {
        Remove-Item -Path $TmpDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
