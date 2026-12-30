# Windows QA for Soul-do v250

Run tools/windows/TestGamit.gd with graphics enabled to check the 68 designs, 19 animations and visibility between the Eresa benches and side tables. The headless run checks placement, collision, lights and seals only. Use a separate test profile as below.

Run tools/windows/TestReserba.gd headlessly in a separate, empty APPDATA directory ending in Soul-do-Isidro-qa. It simulates blocked writes, backup loss and damaged photos in its own throwaway slots. It checks that failed actions preserve the active slot, autosave backs off and recovered photographs match the current evidence IDs. Never use an existing game profile.

Run tools/windows/TestTanglaw.gd with a fresh APPDATA directory ending in Soul-do-Isidro-qa. Use a windowed Godot console with graphics enabled for the full run. It walks to the ticket and bridge, checks the starter lamp, pier, convent and altar, validates witness reactions and saved journal entries, and compares rendered frames for the player, Eddie, reflections, shadows, the nightmare enemy and every apparition in Cases 041–050. Headless mode skips the 15 frame comparisons. Check both the error stream and the final failure count.

Use tools/windows/TestDaan.gd with its own empty test profile to check the Silong entrance, Q018 and Q019 clues, Q005 navigation, day and night shop access, inventory capacity and 33 room save round trips.

Run tools/windows/TestRoutes.gd with the Godot console in headless mode using a fresh APPDATA directory ending in Soul-do-Isidro-qa. It checks the north trails, crossings, weather choices, resident routes and reachability of doors. Use separate empty profiles for TestIsidro.gd and TestGalaw.gd. TestGalaw covers Eddie Hardware, conversations, the 36 character designs, family routines and pet detours at six frame rates. Run TestTawid.gd with its own empty profile for the alley and road pet loops, rush-hour queues, venue collisions, tutorial clearance and 320 cashier positions across all 16 shops.

Build on 64-bit Windows with Windows PowerShell or PowerShell 7, the .NET Framework 4.x compiler and the Godot 4.7.2 console. Use the tested, self-contained Windows export. The installer embeds Soul-do.exe, CREDITS.txt, GABAY.txt and GODOT-NOTICES.txt. The playtest app embeds the matching executable digest and 100 quest titles.

```powershell
$folder = Resolve-Path .\Soul-do-Windows-v250
.\tools\windows\Build-Setup.ps1 -GameFolder $folder -Destination .\Setup.exe
.\tools\windows\Build-Playtest.ps1 -GameFolder $folder -GodotConsole $godotConsole -Destination .\Playtest.exe
```

Set `$godotConsole` to the matching Godot console executable. Choose new output filenames outside the Godot project. Keep the playtest app next to the portable folder, beside Soul-do.exe or on a computer with the matching per-user installation.

## San Isidro art and navigation

Use the matching Godot console to test all 34 redesigned destinations, mall stores, fair attractions, convent, elevator prompts and spirit animations. The script refuses to start outside its dedicated profile. Run this block in PowerShell with the variables above.

```powershell
$previous = $env:APPDATA
$qaRoot = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
try {
    $env:APPDATA = Join-Path $qaRoot 'Soul-do-Isidro-qa'
    [IO.Directory]::CreateDirectory($env:APPDATA) | Out-Null
    & $godotConsole --headless --main-pack (Join-Path $folder 'Soul-do.exe') --script (Resolve-Path .\tools\windows\TestIsidro.gd)
    if ($LASTEXITCODE -ne 0) { throw 'Isidro checks failed.' }
} finally {
    $env:APPDATA = $previous
}
```

The success line is `QA 510 checks / 0 failures`. The temporary profile stays in `$qaRoot` for review.

## Automated checks

Run each check from PowerShell. The two apps use a graphical Windows session. Each command must return exit code 0. Test files go into uniquely named directories in the current temporary folder.

```powershell
(Start-Process .\Setup.exe -ArgumentList '--test-extract' -Wait -PassThru).ExitCode
(Start-Process .\Setup.exe -ArgumentList '--test-lifecycle' -Wait -PassThru).ExitCode
(Start-Process .\Playtest.exe -ArgumentList '--self-test' -Wait -PassThru).ExitCode
```

For a save round trip with the installed package, run the following in a fresh Windows PowerShell 5.1 process. Use the setup executable produced by this source tree. The test uses the Godot console to run TestInstall.gd against the installed executable before and after reinstalling in a disposable folder. It checks slot 1, the Avenida map and the wallet. The release game itself is also launched from a temporary shortcut.

```powershell
.\tools\windows\TestReinstall.ps1 -SetupFile .\Setup.exe -GodotConsole $godotConsole
```

* The installer checks extraction and can run a temporary install, launch via a real shortcut, restore a missing guide and uninstall. The lifecycle test checks modified files, a temporary file lock, a profile marker and unrelated files. See `SoulDo-Test-*/result.txt`.
* The playtest app checks the progress estimate for 101 synthetic save states, exercises a throwaway checklist and launches the release for FPS and memory sampling. See `Playtest-*/test-results.txt` and the session result in the same directory.

## Tests that require a player or another machine

1. On clean Windows, run Setup, launch from the new desktop shortcut and create a throwaway save. Close the game. Reopen Setup, choose Uninstall and confirm. Verify the shortcut and installed files are gone. Reinstall, load the same save and check the evidence before removing the game again. Keep Setup for repairs or removal.
2. For the human run, launch the game from Playtest and use New Game in slot 1. Resume that same slot from Playtest after breaks. The separate profile, notes, checklist and session reports stay in `%LOCALAPPDATA%\Soul-do Playtest\v250`. The save estimate never checks off a case. Use Space to confirm each case after playing it. Verify the last choice, credits, teaser and reload after case 100.
3. On a separate low-end laptop, use Low at 1280 × 720 and play actively for at least 30 minutes. Record the machine, power mode, slow scenes, audio problems and time away from the game. Close the game normally before collecting the session log, memory CSV and result. The readings include menus and pauses.

These are offline tools. Keep all player data, logs and built executables out of version control.
