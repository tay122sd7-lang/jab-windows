$ErrorActionPreference = "Continue"
$ProgressPreference = "SilentlyContinue"
New-Item -ItemType Directory -Force out | Out-Null
function Log($m) { $line = "[$(Get-Date -Format HH:mm:ss)] $m"; Write-Host $line; Add-Content out\report.txt $line }

$os = Get-CimInstance Win32_OperatingSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
Log "OS: $($os.Caption) $($os.Version)"
Log "CPU: $($cpu.Name) / cores: $($cpu.NumberOfCores)"
Log "RAM GB: $([math]::Round($os.TotalVisibleMemorySize/1MB,1))"
Log "User: $env:USERNAME Host: $env:COMPUTERNAME"

$installer = "$env:RUNNER_TEMP\RobloxStudioInstaller.exe"
Log "Downloading Studio installer..."
Invoke-WebRequest -Uri "https://setup.rbxcdn.com/RobloxStudioInstaller.exe" -OutFile $installer -UseBasicParsing -TimeoutSec 180
$f = Get-Item $installer
Log "Installer size MB: $([math]::Round($f.Length/1MB,1))"
$sig = Get-AuthenticodeSignature $installer
Log "Signature: $($sig.Status) / $($sig.SignerCertificate.Subject)"

Log "Starting installer..."
Start-Process -FilePath $installer
$deadline = (Get-Date).AddMinutes(5)
$studio = $null
while ((Get-Date) -lt $deadline) {
  $studio = Get-ChildItem "$env:LOCALAPPDATA\Roblox\Versions" -Recurse -Filter "RobloxStudioBeta.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($studio) { break }
  Start-Sleep -Seconds 10
}
if ($studio) { Log "Studio installed: $($studio.FullName)" } else { Log "Studio exe NOT found after 5 min" }
Start-Sleep -Seconds 20

try {
  Add-Type -AssemblyName System.Windows.Forms,System.Drawing
  $b = [System.Windows.Forms.SystemInformation]::VirtualScreen
  $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
  $bmp.Save("$PWD\out\desktop.png")
  Log "Screenshot: $($b.Width)x$($b.Height)"
} catch { Log "Screenshot failed: $_" }
Log "Done"

# Return evidence to the repo so Muse can read it without Actions log access
try {
  New-Item -ItemType Directory -Force results | Out-Null
  Copy-Item out\* results\ -Force -ErrorAction SilentlyContinue
  git config user.email "jab-windows@users.noreply.github.com"
  git config user.name "Jab Windows"
  git add results
  git commit -m "Windows run results [skip ci]" | Out-Null
  git push | Out-Null
  Log "Results pushed to repo"
} catch { Log "Results push failed: $_" }
