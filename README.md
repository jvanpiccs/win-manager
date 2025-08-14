WinKeyRemap (CapsLock → Ctrl)

Structure:
- win-manager.sln — solution file
- src/WinKeyRemap/WinKeyRemap.csproj — Windows Forms app (SDK style)
- src/WinKeyRemap/Program.cs — low-level keyboard hook, remaps CapsLock to Left Ctrl while running; tray icon with Exit

Requirements
- Windows 10 or newer
- .NET 8 SDK for building (runtime included if publishing self-contained)

Build and run (from Windows PowerShell)
1) Install .NET 8 SDK:
   https://dotnet.microsoft.com/download
2) Clone or copy this folder onto your Windows machine.
3) From the project root (where win-manager.sln lives), build Release:

   dotnet build win-manager.sln -c Release

4) Run the app (Release build):

   dotnet run --project src/WinKeyRemap/WinKeyRemap.csproj -c Release

   The app runs without a visible window; a tray icon appears named "Caps→Ctrl mapper". Right‑click → Exit to quit.

Create a portable binary (single-file exe)
- Produce a single .exe you can copy anywhere (no install). Choose one:

  a) Framework-dependent single-file (requires .NET Desktop Runtime installed):

     dotnet publish src/WinKeyRemap/WinKeyRemap.csproj -c Release -r win-x64 -p:PublishSingleFile=true

  b) Self-contained single-file (bundles .NET; larger binary, no runtime needed):

     dotnet publish src/WinKeyRemap/WinKeyRemap.csproj -c Release -r win-x64 -p:PublishSingleFile=true -p:SelfContained=true

- Output folder:
  src/WinKeyRemap/bin/Release/net8.0-windows/win-x64/publish

- Optional hardening flags:
  -p:PublishTrimmed=true -p:TrimMode=partial -p:DebugType=none -p:IncludeNativeLibrariesForSelfExtract=true

Install/auto-start options
- Shortcut in Startup folder: press Win+R, run "shell:startup", place a shortcut to the published exe there.
- Task Scheduler (recommended if you need elevated run): create task “At log on”, point to exe, check “Run with highest privileges”.

Build helper script (PowerShell)
- From the repo root on Windows PowerShell:

  # Build + publish framework-dependent single-file (win-x64, Release)
  ./build.ps1

  # Build + publish self-contained single-file (bundles runtime)
  ./build.ps1 -SelfContained

  # Choose configuration/runtime
  ./build.ps1 -Configuration Debug -Runtime win-arm64

Output exe will be in:
  src/WinKeyRemap/bin/<Configuration>/net8.0-windows/<Runtime>/publish

Notes
- Uses WH_KEYBOARD_LL and SendInput; affects the current logon session only.
- Elevated apps do not see hooks from non-elevated processes (and vice versa).
- While running, CapsLock no longer toggles; it acts as Left Ctrl.
