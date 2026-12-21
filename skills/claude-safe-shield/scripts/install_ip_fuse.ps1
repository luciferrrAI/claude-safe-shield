# Windows PowerShell 5.1 / PowerShell 7. Run in the host you use for Claude.
[CmdletBinding(DefaultParameterSetName='Install')]
param(
    [Parameter(Mandatory,Position=0,ParameterSetName='Install')][string]$ExpectedIP,
    [Parameter(ParameterSetName='Install')][string]$ClaudePath,
    [Parameter(Mandatory,ParameterSetName='Remove')][switch]$Uninstall
)
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Use install_ip_fuse.sh on Unix.' }
$profileFile = $PROFILE.CurrentUserCurrentHost
$dir = Join-Path (Split-Path $profileFile) 'ClaudeSafeShield'
$loader = Join-Path $dir 'shield.ps1'
$line = ". '" + $loader.Replace("'","''") + "' # Claude Safe Shield"
$old = if (Test-Path -LiteralPath $profileFile) { [IO.File]::ReadAllText($profileFile) } else { '' }
$pattern = '(?m)^' + [regex]::Escape($line) + '\r?\n?'
$clean = [regex]::Replace($old,$pattern,'')
if ($Uninstall) {
    if ($old -eq $clean) { Write-Host 'No managed profile entry found.'; return }
    $new = $clean
} else {
    $ip = [Net.IPAddress]::Parse($ExpectedIP)
    if ($ip.AddressFamily -ne 'InterNetwork' -or $ip.ToString() -cne $ExpectedIP) { throw 'Expected a canonical IPv4 address.' }
    if (!$ClaudePath) {
        $ClaudePath = Join-Path $HOME '.local\bin\claude.exe'
        if (!(Test-Path -LiteralPath $ClaudePath)) {
            $ClaudePath = (Get-Command claude.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
        }
    }
    $exe = Get-Item -LiteralPath $ClaudePath
    if ($exe.PSIsContainer -or $exe.Name -ne 'claude.exe') { throw 'Select the native claude.exe.' }
    if (Test-Path Alias:claude) { throw 'Resolve the existing claude alias first.' }
    if ((Test-Path Function:claude) -and $old -eq $clean) { throw 'Existing claude function detected.' }
    if ((Test-Path -LiteralPath $loader) -and (Get-Content -LiteralPath $loader -TotalCount 1) -ne '# Claude Safe Shield') { throw 'Unmanaged loader exists.' }
    $body = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'windows_fuse.ps1'))
    $body = $body.Replace('__EXPECTED__',$ExpectedIP).Replace('__EXE__',$exe.FullName.Replace("'","''"))
    [void][IO.Directory]::CreateDirectory($dir)
    [IO.File]::WriteAllText($loader,$body,[Text.Encoding]::UTF8)
    $new = $clean
    if ($new -and !$new.EndsWith("`n")) { $new += "`r`n" }
    $new += "$line`r`n"
}
if ($new -cne $old) {
    if (Test-Path -LiteralPath $profileFile) {
        $backup = "$profileFile.shield-$([guid]::NewGuid()).bak"
        Copy-Item -LiteralPath $profileFile -Destination $backup
        Write-Host "Backup: $backup"
    }
    [IO.File]::WriteAllText($profileFile,$new,[Text.Encoding]::UTF8)
}
if ($Uninstall) {
    if ((Test-Path -LiteralPath $loader) -and (Get-Content -LiteralPath $loader -TotalCount 1) -eq '# Claude Safe Shield') { Remove-Item -LiteralPath $loader }
    Write-Host 'Removed. Restart this PowerShell host.'
} else {
    . $loader
    Write-Host "Installed for this PowerShell host. Verify after restart: Get-Command claude"
}
