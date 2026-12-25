$ErrorActionPreference = "Continue"
New-Item -ItemType Directory -Force out | Out-Null

$os = Get-CimInstance Win32_OperatingSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$disk = Get-PSDrive C
$report = @(
  "OS: $($os.Caption) $($os.Version)"
  "CPU: $($cpu.Name) / cores: $($cpu.NumberOfCores)"
  "RAM GB: $([math]::Round($os.TotalVisibleMemorySize/1MB,1))"
  "Free disk GB: $([math]::Round($disk.Free/1GB,1))"
  "User: $env:USERNAME  Host: $env:COMPUTERNAME"
)
$report | Tee-Object out\report.txt

$url = "https://setup.rbxcdn.com/RobloxStudioLauncherBeta.exe"
Invoke-WebRequest -Uri $url -OutFile "$env:RUNNER_TEMP\RobloxStudioLauncherBeta.exe"
$f = Get-Item "$env:RUNNER_TEMP\RobloxStudioLauncherBeta.exe"
"Installer size MB: $([math]::Round($f.Length/1MB,1))" | Tee-Object -Append out\report.txt
$sig = Get-AuthenticodeSignature $f.FullName
"Signature: $($sig.Status) / $($sig.SignerCertificate.Subject)" | Tee-Object -Append out\report.txt

$p = Start-Process "$env:RUNNER_TEMP\RobloxStudioLauncherBeta.exe" -PassThru
$deadline = (Get-Date).AddMinutes(6)
$studio = $null
while ((Get-Date) -lt $deadline) {
  $studio = Get-ChildItem "$env:LOCALAPPDATA\Roblox\Versions" -Recurse -Filter "RobloxStudioBeta.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($studio) { break }
  Start-Sleep -Seconds 10
}
if ($studio) { "Studio installed: $($studio.FullName)" | Tee-Object -Append out\report.txt }
else { "Studio exe NOT found" | Tee-Object -Append out\report.txt }
Get-Process Roblox* -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

try {
  Add-Type -AssemblyName System.Windows.Forms,System.Drawing
  $b = [System.Windows.Forms.SystemInformation]::VirtualScreen
  $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
  $bmp.Save("$PWD\out\desktop.png")
  "Screenshot: $($b.Width)x$($b.Height)" | Tee-Object -Append out\report.txt
} catch { "Screenshot failed: $_" | Tee-Object -Append out\report.txt }
