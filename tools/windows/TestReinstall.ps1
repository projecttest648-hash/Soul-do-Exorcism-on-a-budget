# Windows PowerShell 5.1, in a separate process. Only use the built installer.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$SetupFile,
    [Parameter(Mandatory)][string]$GodotConsole
)
$ErrorActionPreference = 'Stop'
$script:engine = (Get-Item -LiteralPath $GodotConsole).FullName
$script:probe = Join-Path $PSScriptRoot 'TestInstall.gd'
$installer = (Get-Item -LiteralPath $SetupFile).FullName
$assembly = [Reflection.Assembly]::LoadFrom($installer)
if ($assembly.GetName().Version.Major -ne 250) { throw 'Use the matching v250 installer.' }
$exercise = [Action[string,string]]{
    param($gameFile,$phase)
    if ((Split-Path $env:APPDATA -Leaf) -ne 'Soul-do-Setup-qa') { throw 'Not the test profile.' }
    $log = Join-Path (Split-Path $env:APPDATA -Parent) ($phase+'.log')
    Write-Output "Slot test $phase" | Out-Host
    $arguments = @('--headless','--main-pack', ('"'+$gameFile+'"'), '--log-file', ('"'+$log+'"'), '--script', ('"'+$script:probe+'"'), '--', $phase)
    $proc = Start-Process -FilePath $script:engine -ArgumentList $arguments -WindowStyle Hidden -PassThru
    if (!$proc.WaitForExit(120000)) {
        $proc.Kill()
        throw 'The isolated save test timed out.'
    }
    $lines = Get-Content -LiteralPath $log -Raw
    if ($proc.ExitCode -ne 0 -or $lines -match 'ERROR:' -or !$lines.Contains("PASS test slot $phase Avenida 247")) {
        throw "Save verification failed. See $log"
    }
    Write-Output "PASS $phase Avenida 247" | Out-Host
}
if ([Setup]::TestReinstall($exercise) -ne 0) { throw 'Check result.txt in the temporary SoulDo-Test folder.' }
Write-Output 'PASS install, create slot, repair, remove, reinstall, load slot and remove again.'
