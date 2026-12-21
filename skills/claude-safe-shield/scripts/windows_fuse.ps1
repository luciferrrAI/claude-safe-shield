# Claude Safe Shield
function global:claude {
    $target = '__EXE__'
    if ($args.Count -eq 1 -and $args[0] -cin @('--version','-v','--help','-h')) {
        & $target @args
        return
    }
    foreach ($url in @('https://api.ipify.org','https://ipinfo.io/ip')) {
        $result = & "$env:SystemRoot\System32\curl.exe" -q -4 -fsS --http1.1 --max-time 6 --retry 1 $url
        if ($LASTEXITCODE -ne 0 -or ($result -join "`n").Trim() -cne '__EXPECTED__') {
            throw "Claude blocked: unexpected IPv4 or unavailable probe ($url). Check proxy and TUN."
        }
    }
    & $target @args
}
