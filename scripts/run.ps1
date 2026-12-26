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

# 2) Install Roblox Studio directly from deployment packages (official installer hangs on runners)
$studio = Get-ChildItem "$env:LOCALAPPDATA\Roblox\Versions" -Recurse -Filter "RobloxStudioBeta.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $studio) {
  try {
    $ver = $null
    foreach ($u in @("https://clientsettingscdn.roblox.com/v2/client-version/WindowsStudio64","https://clientsettings.roblox.com/v2/client-version/WindowsStudio64")) {
      try { $ver = (Invoke-RestMethod -Uri $u -TimeoutSec 30).clientVersionUpload; if ($ver) { Log "Version source: $u"; break } } catch { Log "Version fetch failed $u : $_" }
    }
    Log "Studio version: $ver"
    $versionDir = "$env:LOCALAPPDATA\Roblox\Versions\$ver"
    New-Item -ItemType Directory -Force $versionDir | Out-Null
    $manifest = (Invoke-WebRequest -Uri "https://setup.rbxcdn.com/$ver-rbxPkgManifest.txt" -UseBasicParsing -TimeoutSec 60).Content
    $pkgs = @($manifest -split "`r?`n" | Where-Object { $_ -match '\.zip$' } | ForEach-Object { $_.Trim() })
    Log "Packages in manifest: $($pkgs.Count) - $($pkgs -join ', ')"
    $dirs = @{
      "RobloxStudio.zip"=""; "RobloxStudioLauncherBeta.zip"=""; "redist.zip"="";
      "shaders.zip"="shaders\"; "ssl.zip"="ssl\";
      "content-avatar.zip"="content\avatar\"; "content-configs.zip"="content\configs\";
      "content-fonts.zip"="content\fonts\"; "content-sky.zip"="content\sky\";
      "content-sounds.zip"="content\sounds\"; "content-textures2.zip"="content\textures\";
      "content-models.zip"="content\models\"; "content-textures3.zip"="PlatformContent\pc\textures\";
      "content-terrain.zip"="PlatformContent\pc\terrain\"; "content-platform-fonts.zip"="PlatformContent\pc\fonts\";
      "content-platform-dictionaries.zip"="PlatformContent\pc\shared_compression_dictionaries\";
      "extracontent-luapackages.zip"="ExtraContent\LuaPackages\"; "extracontent-translations.zip"="ExtraContent\translations\";
      "extracontent-models.zip"="ExtraContent\models\"; "extracontent-textures.zip"="ExtraContent\textures\";
      "extracontent-places.zip"="ExtraContent\places\"; "extracontent-scripts.zip"="ExtraContent\scripts\";
      "BuiltInPlugins.zip"="BuiltInPlugins\"; "BuiltInStandalonePlugins.zip"="BuiltInStandalonePlugins\";
      "ApplicationConfig.zip"="ApplicationConfig\"; "Qml.zip"="Qml\"; "Plugins.zip"="Plugins\";
      "StudioFonts.zip"="StudioFonts\"; "Libraries.zip"=""; "LibrariesQt5.zip"="";
      "content-qt_translations.zip"="content\qt_translations\"; "content-studio_svg_textures.zip"="content\studio_svg_textures\";
      "content-api-docs.zip"="content\api-docs\"; "studiocontent-models.zip"="StudioContent\models\"; "studiocontent-textures.zip"="StudioContent\textures\"; "WebView2RuntimeInstaller.zip"="WebView2RuntimeInstaller\";
      "WebView2.zip"="WebView2RuntimeInstaller\"
    }
    foreach ($pkg in $pkgs) {
      $dest = if ($dirs.ContainsKey($pkg)) { Join-Path $versionDir $dirs[$pkg] } else { Log "UNKNOWN package $pkg -> version root"; $versionDir }
      $zip = "$env:RUNNER_TEMP\$pkg"
      Log "Downloading $pkg ..."
      Invoke-WebRequest -Uri "https://setup.rbxcdn.com/$ver-$pkg" -OutFile $zip -UseBasicParsing -TimeoutSec 600
      Log "Extracting $pkg ($([math]::Round((Get-Item $zip).Length/1MB,1)) MB) -> $dest"
      New-Item -ItemType Directory -Force $dest | Out-Null
      # Roblox package zips have entries starting with backslash; extract manually sanitizing paths
      Add-Type -AssemblyName System.IO.Compression.FileSystem
      $archive = [System.IO.Compression.ZipFile]::OpenRead($zip)
      try {
        foreach ($entry in $archive.Entries) {
          $rel = $entry.FullName.TrimStart('\','/')
          if (-not $rel) { continue }
          $target = Join-Path $dest $rel
          if ($entry.FullName.EndsWith('\') -or $entry.FullName.EndsWith('/')) { New-Item -ItemType Directory -Force $target | Out-Null; continue }
          New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
          [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $target, $true)
        }
      } finally { $archive.Dispose() }
      Remove-Item $zip -Force -ErrorAction SilentlyContinue
    }
    $appSettings = "<?xml version=`"1.0`" encoding=`"UTF-8`"?>`n<Settings>`n`t<ContentFolder>content</ContentFolder>`n`t<BaseUrl>http://www.roblox.com</BaseUrl>`n</Settings>`n"
    Set-Content -Path (Join-Path $versionDir "AppSettings.xml") -Value $appSettings -Encoding UTF8
    Log "AppSettings.xml written"
    $studio = Get-ChildItem $versionDir -Recurse -Filter "RobloxStudioBeta.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
  } catch { Log "Package install FAILED: $_" }
}
if ($studio) { Log "Studio exe: $($studio.FullName)" } else { Log "Studio exe NOT found" }

# Push helper: commit results/ and push, rebasing over any concurrent pushes
function Push-Results($msg) {
  git config user.email "jab-windows@users.noreply.github.com"
  git config user.name "Jab Windows"
  for ($try = 1; $try -le 4; $try++) {
    try {
      $stash = "$env:RUNNER_TEMP\results-stash"
      Remove-Item $stash -Recurse -Force -ErrorAction SilentlyContinue
      New-Item -ItemType Directory -Force $stash | Out-Null
      Copy-Item out\* $stash\ -Force -ErrorAction SilentlyContinue
      git fetch origin main | Out-Null
      git reset --hard origin/main | Out-Null
      New-Item -ItemType Directory -Force results | Out-Null
      Copy-Item "$stash\*" results\ -Force -ErrorAction SilentlyContinue
      git add results
      git commit -m "$msg [skip ci]" | Out-Null
      git push origin main
      if ($LASTEXITCODE -eq 0) { Log "Pushed: $msg (try $try)"; return }
      Log "Push try $try exit $LASTEXITCODE"
    } catch { Log "Push failed ($msg try $try): $_" }
    Start-Sleep -Seconds 5
  }
}

# 3) Open the place in Studio, push login screen fast, wait for Quick Log In, then screenshot map
if ($studio -and (Test-Path $place)) {
  Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
  Start-Sleep -Seconds 3
  Log "Opening place in Studio (EditFile)..."
  Start-Process -FilePath $studio.FullName -ArgumentList "--task", "EditFile", "--localPlaceFile", "`"$place`""
  Start-Sleep -Seconds 60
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
  Start-Sleep -Seconds 10
  # Click "Quick Sign-in" button. In the 1024x768 screenshot the login
  # window is NOT maximized: button center is ~(504,478). The old click
  # at y=630 landed below the window and never pressed the button.
  Add-Type -AssemblyName System.Windows.Forms
  function Click-At([double]$fx, [double]$fy) {
    $scr = [System.Windows.Forms.SystemInformation]::VirtualScreen
    $cx = [int]($scr.X + $scr.Width * $fx)
    $cy = [int]($scr.Y + $scr.Height * $fy)
    [Mouse]::SetCursorPos($cx, $cy) | Out-Null
    Start-Sleep -Milliseconds 600
    [Mouse]::mouse_event(0x0002, 0, 0, 0, [IntPtr]::Zero)
    Start-Sleep -Milliseconds 200
    [Mouse]::mouse_event(0x0004, 0, 0, 0, [IntPtr]::Zero)
    Log "Clicked at $cx,$cy (screen $($scr.Width)x$($scr.Height))"
  }
  try {
    Add-Type @"
using System; using System.Runtime.InteropServices;
public class Mouse { [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, IntPtr e); }
"@
    Shot "login-before.png"
    $beforeHash = (Get-FileHash out\login-before.png -ErrorAction SilentlyContinue).Hash
    # Focus the Studio window by clicking its title bar, then the button
    Click-At (504/1024) (24/768)
    Start-Sleep -Seconds 1
    Click-At (504/1024) (478/768)
    Start-Sleep -Seconds 6
    Shot "login-after1.png"
    $h1 = (Get-FileHash out\login-after1.png -ErrorAction SilentlyContinue).Hash
    if ($h1 -eq $beforeHash) {
      Log "Screen unchanged after coordinate click, trying keyboard Tab navigation"
      # Click username field, then Tab: password -> Log In -> Forgot -> Email code -> Quick Sign-in
      Click-At (504/1024) (213/768)
      Start-Sleep -Milliseconds 800
      for ($i = 0; $i -lt 5; $i++) {
        [System.Windows.Forms.SendKeys]::SendWait("{TAB}")
        Start-Sleep -Milliseconds 600
      }
      Shot "login-tab.png"
      [System.Windows.Forms.SendKeys]::SendWait("{ENTER}")
      Start-Sleep -Seconds 6
      Shot "login-after2.png"
      $h2 = (Get-FileHash out\login-after2.png -ErrorAction SilentlyContinue).Hash
      if ($h2 -eq $beforeHash) {
        Log "Still unchanged, retrying coordinate click with offsets"
        foreach ($yy in 468, 488, 478) {
          Click-At (504/1024) ($yy/768)
          Start-Sleep -Seconds 5
          Shot "login-after3.png"
          $h3 = (Get-FileHash out\login-after3.png -ErrorAction SilentlyContinue).Hash
          if ($h3 -ne $beforeHash) { Log "Screen changed after offset click y=$yy"; break }
        }
      }
    } else {
      Log "Screen changed after Quick Sign-in click"
    }
  } catch { Log "Quick Sign-in click failed: $_" }
  Start-Sleep -Seconds 5
  Shot "login.png"
  Copy-Item out\login.png out\studio.png -Force -ErrorAction SilentlyContinue
  Log "Login screen captured, pushing immediately for Quick Log In"
  Push-Results "Studio login screen for quick sign-in"

  # Wait for sign-in: poll screenshot change vs login shot (workflow timeout is 20m total)
  $loginHash = (Get-FileHash out\login.png -ErrorAction SilentlyContinue).Hash
  $deadline = (Get-Date).AddMinutes(13)
  $loggedIn = $false
  $lastRefresh = Get-Date
  while ((Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 20
    $proc = Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
    if (-not $proc) { Log "Studio process gone while waiting"; break }
    Shot "probe.png"
    $h = (Get-FileHash out\probe.png -ErrorAction SilentlyContinue).Hash
    if ($h -and $loginHash -and $h -ne $loginHash) {
      # Confirm change persists (not a transient frame)
      Start-Sleep -Seconds 20
      Shot "probe2.png"
      $h2 = (Get-FileHash out\probe2.png -ErrorAction SilentlyContinue).Hash
      if ($h2 -ne $loginHash) { $loggedIn = $true; Log "Screen changed from login - sign-in likely completed, window: $($proc.MainWindowTitle)"; break }
    }
    # Refresh login image every ~2 min in case the quick code rotated
    if (((Get-Date) - $lastRefresh).TotalMinutes -ge 2) {
      Copy-Item out\probe.png out\login.png -Force -ErrorAction SilentlyContinue
      $loginHash = (Get-FileHash out\login.png -ErrorAction SilentlyContinue).Hash
      Log "Refreshing login screen image"
      Push-Results "Studio login screen refreshed"
      $lastRefresh = Get-Date
    }
    Log "Still waiting for sign-in..."
  }
  Remove-Item out\probe.png,out\probe2.png -Force -ErrorAction SilentlyContinue
  if ($loggedIn) {
    Log "Waiting for place to load..."
    Start-Sleep -Seconds 60
    try {
      $proc = Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
      if ($proc) { [Win]::ShowWindowAsync($proc.MainWindowHandle, 3) | Out-Null; [Win]::SetForegroundWindow($proc.MainWindowHandle) | Out-Null; Log "Studio window now: $($proc.MainWindowTitle)" }
    } catch { Log "Maximize2 failed: $_" }
    Start-Sleep -Seconds 15
    Shot "studio-final.png"
    Start-Sleep -Seconds 20
    Shot "studio-final2.png"
  } else {
    Log "Sign-in not detected before deadline"
    Shot "studio-final.png"
  }
  Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
}
Log "Done"
Push-Results "Studio quick sign-in session results"

# Quick sign-in click fix 2026-12-26 (button at 504,478 not 492,630)
