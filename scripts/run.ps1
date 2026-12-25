# Jab Windows: build islands place with Lune, open it in Roblox Studio, screenshot, push results.
# Repo layout expected anywhere in the repo: build-place.luau + islands.server.lua (same folder).
$ErrorActionPreference = "Continue"
$ProgressPreference = "SilentlyContinue"
New-Item -ItemType Directory -Force out | Out-Null
function Log($m) { $line = "[$(Get-Date -Format HH:mm:ss)] $m"; Write-Host $line; Add-Content out\report.txt $line }
function Shot($name) {
  try {
    Add-Type -AssemblyName System.Windows.Forms,System.Drawing
    $b = [System.Windows.Forms.SystemInformation]::VirtualScreen
    $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
    $bmp.Save("$PWD\out\$name")
    Log "Screenshot $name $($b.Width)x$($b.Height)"
  } catch { Log "Screenshot $name failed: $_" }
}

$os = Get-CimInstance Win32_OperatingSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
Log "OS: $($os.Caption) $($os.Version) | CPU cores: $($cpu.NumberOfCores) | RAM GB: $([math]::Round($os.TotalVisibleMemorySize/1MB,1))"

# 1) Build the place file with Lune (islands already built inside, visible in edit mode)
$buildDir = (Get-ChildItem -Recurse -Filter "build-place.luau" | Select-Object -First 1).Directory.FullName
Log "Build dir: $buildDir"
$luneZip = "$env:RUNNER_TEMP\lune.zip"
Invoke-WebRequest -Uri "https://github.com/lune-org/lune/releases/download/v0.11.2/lune-0.11.2-windows-x86_64.zip" -OutFile $luneZip -UseBasicParsing -TimeoutSec 180
Expand-Archive $luneZip -DestinationPath "$env:RUNNER_TEMP\lune" -Force
$lune = "$env:RUNNER_TEMP\lune\lune.exe"
Log "Lune: $(& $lune --version)"
$place = "$PWD\out\BillionaireBeach.rbxl"
Push-Location $buildDir
& $lune run build-place.luau $place 2>&1 | ForEach-Object { Log "lune: $_" }
Pop-Location
if (Test-Path $place) { Log "Place built: $([math]::Round((Get-Item $place).Length/1KB)) KB" } else { Log "Place build FAILED" }

# 2) Install Roblox Studio if needed
$studio = Get-ChildItem "$env:LOCALAPPDATA\Roblox\Versions" -Recurse -Filter "RobloxStudioBeta.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $studio) {
  $installer = "$env:RUNNER_TEMP\RobloxStudioInstaller.exe"
  Log "Downloading Studio installer..."
  Invoke-WebRequest -Uri "https://setup.rbxcdn.com/RobloxStudioInstaller.exe" -OutFile $installer -UseBasicParsing -TimeoutSec 180
  $sig = Get-AuthenticodeSignature $installer
  Log "Installer signature: $($sig.Status) / $($sig.SignerCertificate.Subject)"
  Start-Process -FilePath $installer
  $deadline = (Get-Date).AddMinutes(5)
  while ((Get-Date) -lt $deadline -and -not $studio) {
    Start-Sleep -Seconds 10
    $studio = Get-ChildItem "$env:LOCALAPPDATA\Roblox\Versions" -Recurse -Filter "RobloxStudioBeta.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
  }
}
if ($studio) { Log "Studio exe: $($studio.FullName)" } else { Log "Studio exe NOT found" }

# 3) Open the place in Studio and screenshot the viewport
if ($studio -and (Test-Path $place)) {
  Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
  Start-Sleep -Seconds 3
  Log "Opening place in Studio (EditFile)..."
  Start-Process -FilePath $studio.FullName -ArgumentList "--task", "EditFile", "--localPlaceFile", "`"$place`""
  Start-Sleep -Seconds 75
  # Maximize Studio window
  try {
    Add-Type @"
using System; using System.Runtime.InteropServices;
public class Win { [DllImport("user32.dll")] public static extern bool ShowWindowAsync(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h); }
"@
    $proc = Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
    if ($proc) { [Win]::ShowWindowAsync($proc.MainWindowHandle, 3) | Out-Null; [Win]::SetForegroundWindow($proc.MainWindowHandle) | Out-Null; Log "Studio window: $($proc.MainWindowTitle)" }
    else { Log "No Studio main window yet" }
  } catch { Log "Maximize failed: $_" }
  Start-Sleep -Seconds 15
  Shot "studio.png"
  Start-Sleep -Seconds 30
  Shot "studio2.png"
  Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
}
Log "Done"

# 4) Push evidence back to the repo
try {
  New-Item -ItemType Directory -Force results | Out-Null
  Copy-Item out\* results\ -Force -ErrorAction SilentlyContinue
  git config user.email "jab-windows@users.noreply.github.com"
  git config user.name "Jab Windows"
  git add results
  git commit -m "Studio islands build results [skip ci]" | Out-Null
  git push
  Log "Results pushed"
} catch { Log "Results push failed: $_" }
