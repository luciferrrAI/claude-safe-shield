$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:RUNNER_TEMP "test shield '$([guid]::NewGuid())"
[void][IO.Directory]::CreateDirectory($dir)
$PROFILE = [pscustomobject]@{CurrentUserCurrentHost=(Join-Path $dir 'profile.ps1')}
$file = $PROFILE.CurrentUserCurrentHost
Set-Content -LiteralPath $file -Value '# keep me'
$exe = Join-Path $dir 'claude.exe'
Copy-Item "$env:SystemRoot\System32\whoami.exe" $exe
$install = Join-Path $PSScriptRoot '../skills/claude-safe-shield/scripts/install_ip_fuse.ps1'
foreach ($ip in '192.0.2.1','192.0.2.2') { & $install $ip -ClaudePath $exe }
if (@(Select-String -LiteralPath $file -Pattern 'Claude Safe Shield').Count -ne 1) { throw 'Duplicate loader' }
Remove-Item Function:claude
. $file
if ((Get-Command claude).CommandType -ne 'Function') { throw 'Missing function' }
$loader = Join-Path $dir 'ClaudeSafeShield/shield.ps1'
$body = [IO.File]::ReadAllText($loader).Replace('"$env:SystemRoot\System32\curl.exe"','FakeProbe')
function FakeProbe { $global:LASTEXITCODE = 0; if ($args[-1] -like '*ipinfo*') { $global:second } else { '192.0.2.2' } }
. ([scriptblock]::Create($body))
$global:second = '192.0.2.3'
try { claude; throw 'Mismatch accepted' } catch { if ($_.Exception.Message -notlike 'Claude blocked*') { throw } }
$global:second = '192.0.2.2'
if ((claude) -ne (whoami.exe)) { throw 'Launch failed' }
& $install -Uninstall
if ((Get-Content -LiteralPath $file -Raw).Trim() -ne '# keep me' -or (Test-Path -LiteralPath $loader)) { throw 'Removal failed' }
