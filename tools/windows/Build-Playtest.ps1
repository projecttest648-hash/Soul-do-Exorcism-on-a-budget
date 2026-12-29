# The opt-in tester lives next to the portable directory or runs against a per-user install.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$GameFolder,
    [Parameter(Mandatory)][string]$GodotConsole,
    [Parameter(Mandatory)][string]$Destination
)
$ErrorActionPreference = 'Stop'
$exe = (Get-Item -LiteralPath (Join-Path $GameFolder 'Soul-do.exe')).FullName
$target = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
if (Test-Path -LiteralPath $target) { throw "Choose a new tester filename." }
if ([IO.Path]::GetExtension($target) -ne '.exe') { throw 'Destination must be an .exe.' }
if (!(Get-Content -LiteralPath (Join-Path $GameFolder 'CREDITS.txt') -TotalCount 1).StartsWith('Soul-do v236 ')) {
    throw 'This tester is for the v236 release.'
}
$work = Join-Path ([IO.Path]::GetTempPath()) ('soul-do-check-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $work
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$hash = Join-Path $work 'game.hash'
$titles = Join-Path $work 'quests.txt'
$log = Join-Path $work 'titles.log'
try {
    [IO.File]::WriteAllText($hash, (Get-FileHash -LiteralPath $exe).Hash)
    & $GodotConsole --headless --main-pack $exe --log-file $log --script (Join-Path $PSScriptRoot 'TestTitles.gd') -- $work
    if ($LASTEXITCODE -ne 0 -or [IO.File]::ReadAllLines($titles).Length -ne 100) { throw 'Quest list is incomplete.' }
    & $compiler /nologo /codepage:65001 /optimize+ /target:winexe /reference:System.Windows.Forms.dll /reference:System.Drawing.dll /reference:System.Web.Extensions.dll "/resource:$hash,Soul-do.exe.hash" "/resource:$titles,quests.txt" "/out:$target" (Join-Path $PSScriptRoot 'Playtest.cs')
    if ($LASTEXITCODE -ne 0) { throw 'Could not compile tester.' }
} finally {
    foreach ($file in $hash,$titles,$log) {
        if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file }
    }
    [IO.Directory]::Delete($work,$false)
}
