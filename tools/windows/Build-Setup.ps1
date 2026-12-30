# Build the self-contained offline installer from an already tested Windows v248 export.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$GameFolder,
    [Parameter(Mandatory)][string]$Destination
)
$ErrorActionPreference = 'Stop'
$folder = (Get-Item -LiteralPath $GameFolder).FullName
$target = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
if (Test-Path -LiteralPath $target) { throw "Choose a new installer filename." }
if ([IO.Path]::GetExtension($target) -ne '.exe') { throw "Destination must be an .exe." }
if (!(Get-Content -LiteralPath (Join-Path $folder 'CREDITS.txt') -TotalCount 1).StartsWith('Soul-do v248 ')) {
    throw 'This installer is for the v248 release.'
}
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$flags = @('/nologo','/optimize+','/target:winexe','/reference:System.Drawing.dll','/reference:Microsoft.CSharp.dll','/reference:System.Windows.Forms.dll',"/out:$target")
$work = Join-Path ([IO.Path]::GetTempPath()) ('soul-do-build-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $work
$hashes = @()
try {
    foreach ($name in 'Soul-do.exe','CREDITS.txt','GABAY.txt','GODOT-NOTICES.txt') {
        $source = Join-Path $folder $name
        $digest = Join-Path $work ($name + '.hash')
        [IO.File]::WriteAllText($digest, (Get-FileHash -LiteralPath $source).Hash)
        $hashes += $digest
        $flags += "/resource:$source,$name"
        $flags += "/resource:$digest,$name.hash"
    }
    & $compiler @flags (Join-Path $PSScriptRoot 'Setup.cs')
    if ($LASTEXITCODE -ne 0) { throw 'Could not compile installer.' }
} finally {
    foreach ($file in $hashes) { Remove-Item -LiteralPath $file }
    [IO.Directory]::Delete($work,$false)
}
