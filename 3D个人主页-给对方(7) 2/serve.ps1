# Local preview server - uses only built-in Windows PowerShell (no installs).
# Double-click "启动网页.bat", or run:
#   powershell -NoProfile -ExecutionPolicy Bypass -File serve.ps1
param([int]$Port = 8080, [switch]$Lan)

$root = Join-Path $PSScriptRoot 'dist'
if (-not (Test-Path -LiteralPath $root)) {
  Write-Host "[ERROR] dist folder not found next to this script." -ForegroundColor Red
  exit 1
}
$rootFull = [System.IO.Path]::GetFullPath($root)

$mime = @{
  '.html' = 'text/html; charset=utf-8'
  '.js'   = 'text/javascript; charset=utf-8'
  '.css'  = 'text/css; charset=utf-8'
  '.json' = 'application/json; charset=utf-8'
  '.glb'  = 'model/gltf-binary'
  '.png'  = 'image/png'
  '.jpg'  = 'image/jpeg'
  '.jpeg' = 'image/jpeg'
  '.webp' = 'image/webp'
  '.svg'  = 'image/svg+xml'
  '.ico'  = 'image/x-icon'
  '.woff2' = 'font/woff2'
  '.docx' = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
}

$bindAddr = if ($Lan) { [System.Net.IPAddress]::Any } else { [System.Net.IPAddress]::Loopback }
$listener = New-Object System.Net.Sockets.TcpListener($bindAddr, $Port)
try {
  $listener.Start()
} catch {
  Write-Host "[ERROR] Cannot listen on port $Port (busy?). Try another: -Port 8081" -ForegroundColor Yellow
  exit 1
}

Write-Host ""
Write-Host "  Site is running at:  http://localhost:$Port/" -ForegroundColor Green
Write-Host "  Keep this window open. Close it to stop." -ForegroundColor DarkGray
if ($Lan) {
  Write-Host "  LAN mode: other devices on the same network can open:" -ForegroundColor Cyan
  $ips = [System.Net.Dns]::GetHostAddresses([System.Net.Dns]::GetHostName()) |
    Where-Object { $_.AddressFamily -eq 'InterNetwork' -and $_.IPAddressToString -notlike '127.*' }
  if ($ips) {
    foreach ($ip in $ips) { Write-Host ("    http://" + $ip.IPAddressToString + ":" + $Port + "/") -ForegroundColor Cyan }
  } else {
    Write-Host "    (could not detect LAN IP - run ipconfig to find it)" -ForegroundColor Yellow
  }
  Write-Host "  (Windows firewall may ask for permission - allow it)" -ForegroundColor DarkGray
  Write-Host ""
}
Write-Host ""

function Send-Response($stream, [int]$status, [string]$contentType, [byte[]]$body) {
  $reason = if ($status -eq 200) { 'OK' } elseif ($status -eq 404) { 'Not Found' } else { 'Error' }
  $len = if ($body) { $body.Length } else { 0 }
  $head = "HTTP/1.1 $status $reason`r`nContent-Type: $contentType`r`nContent-Length: $len`r`nCache-Control: no-cache`r`nConnection: close`r`n`r`n"
  $headBytes = [System.Text.Encoding]::ASCII.GetBytes($head)
  $stream.Write($headBytes, 0, $headBytes.Length)
  if ($len -gt 0) { $stream.Write($body, 0, $body.Length) }
  $stream.Flush()
}

while ($true) {
  $client = $null
  try {
    $client = $listener.AcceptTcpClient()
    $stream = $client.GetStream()
    $reader = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::ASCII, $false, 4096, $true)

    $requestLine = $reader.ReadLine()
    if (-not $requestLine) { $client.Close(); continue }

    # drain headers
    while ($true) {
      $line = $reader.ReadLine()
      if ($null -eq $line -or $line -eq '') { break }
    }

    $parts = $requestLine.Split(' ')
    $rawPath = if ($parts.Length -ge 2) { $parts[1] } else { '/' }
    $rawPath = ($rawPath -split '\?')[0]
    $urlPath = [System.Uri]::UnescapeDataString($rawPath)
    if ($urlPath -eq '/' -or $urlPath -eq '') { $urlPath = '/index.html' }

    $file = [System.IO.Path]::GetFullPath((Join-Path $rootFull $urlPath.TrimStart('/')))

    if ($file.StartsWith($rootFull) -and (Test-Path -LiteralPath $file -PathType Leaf)) {
      $bytes = [System.IO.File]::ReadAllBytes($file)
      $ext = [System.IO.Path]::GetExtension($file).ToLower()
      $ct = if ($mime.ContainsKey($ext)) { $mime[$ext] } else { 'application/octet-stream' }
      Send-Response $stream 200 $ct $bytes
    } else {
      $notFound = [System.Text.Encoding]::UTF8.GetBytes('404 Not Found')
      Send-Response $stream 404 'text/plain; charset=utf-8' $notFound
    }
  } catch {
    # ignore single-request errors
  } finally {
    if ($client) { $client.Close() }
  }
}



