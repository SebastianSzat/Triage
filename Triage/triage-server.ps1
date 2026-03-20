# =============================================================================
# triage-server.ps1  —  Lightweight HTTP server for Triage
# =============================================================================
# Serving Triage over http://localhost unlocks two browser features that do
# NOT work on file:// origins:
#   - File System Access API  (silent disk auto-save to a chosen JSON file)
#   - Persistent notification permissions  (survives browser restarts)
#
# Usage
#   powershell -ExecutionPolicy Bypass -File triage-server.ps1
#   powershell -ExecutionPolicy Bypass -File triage-server.ps1 -Port 9090
#
# Open in browser
#   http://localhost:8080/triage.html
#
# Stop
#   Press Ctrl+C in this window (or just close it).
# =============================================================================

param(
    [int]   $Port = 8080,
    [string]$Root = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'

## MIME type map ---------------------------------------------------------------
$mime = @{
    '.html' = 'text/html; charset=utf-8'
    '.htm'  = 'text/html; charset=utf-8'
    '.js'   = 'application/javascript; charset=utf-8'
    '.mjs'  = 'application/javascript; charset=utf-8'
    '.css'  = 'text/css; charset=utf-8'
    '.json' = 'application/json; charset=utf-8'
    '.png'  = 'image/png'
    '.jpg'  = 'image/jpeg'
    '.jpeg' = 'image/jpeg'
    '.gif'  = 'image/gif'
    '.ico'  = 'image/x-icon'
    '.svg'  = 'image/svg+xml; charset=utf-8'
    '.txt'  = 'text/plain; charset=utf-8'
}

## Start listener --------------------------------------------------------------
$prefix   = "http://localhost:$Port/"
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)

try {
    $listener.Start()
} catch {
    Write-Host ""
    Write-Host "  ERROR: Cannot bind to port $Port." -ForegroundColor Red
    Write-Host "  Another process may be using it, or you may need to run as Administrator." -ForegroundColor Yellow
    Write-Host "  Try a different port:  -Port 9090" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

## Banner ----------------------------------------------------------------------
Write-Host ""
Write-Host "  === Triage server is running ===" -ForegroundColor Green
Write-Host ""
Write-Host ("  URL  : " + "http://localhost:$Port/triage.html") -ForegroundColor Cyan
Write-Host "  Root : $Root"
Write-Host ""
Write-Host "  Features unlocked at localhost:" -ForegroundColor Yellow
Write-Host "    [+]  Silent disk auto-save  (File System Access API)"
Write-Host "    [+]  Persistent notification permissions"
Write-Host ""
Write-Host "  Press Ctrl+C to stop the server."
Write-Host ""

## Request loop ----------------------------------------------------------------
try {
    while ($listener.IsListening) {

        ## Wait for next request (blocking)
        $ctx = $listener.GetContext()
        $req = $ctx.Request
        $res = $ctx.Response

        ## Map URL path to a file on disk
        $urlPath  = $req.Url.LocalPath.TrimStart('/')
        if ($urlPath -eq '') { $urlPath = 'triage.html' }

        ## Prevent path-traversal: resolve and ensure it stays inside $Root
        $filePath = [System.IO.Path]::GetFullPath((Join-Path $Root $urlPath))
        $rootFull = [System.IO.Path]::GetFullPath($Root)

        if (-not $filePath.StartsWith($rootFull)) {
            ## Path traversal attempt — return 403
            $body = [System.Text.Encoding]::UTF8.GetBytes('403 Forbidden')
            $res.StatusCode      = 403
            $res.ContentType     = 'text/plain'
            $res.ContentLength64 = $body.Length
            $res.OutputStream.Write($body, 0, $body.Length)
            $res.OutputStream.Close()
            Write-Host ("  $(Get-Date -Format 'HH:mm:ss')  BLOCKED  $($req.Url.LocalPath)") -ForegroundColor Red
            continue
        }

        if (Test-Path $filePath -PathType Leaf) {
            $ext   = [System.IO.Path]::GetExtension($filePath).ToLower()
            $ct    = if ($mime.ContainsKey($ext)) { $mime[$ext] } else { 'application/octet-stream' }
            $bytes = [System.IO.File]::ReadAllBytes($filePath)

            $res.StatusCode      = 200
            $res.ContentType     = $ct
            $res.ContentLength64 = $bytes.Length
            $res.OutputStream.Write($bytes, 0, $bytes.Length)
            Write-Host ("  $(Get-Date -Format 'HH:mm:ss')  200  $($req.Url.LocalPath)")
        } else {
            $body = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found: $urlPath")
            $res.StatusCode      = 404
            $res.ContentType     = 'text/plain; charset=utf-8'
            $res.ContentLength64 = $body.Length
            $res.OutputStream.Write($body, 0, $body.Length)
            Write-Host ("  $(Get-Date -Format 'HH:mm:ss')  404  $($req.Url.LocalPath)") -ForegroundColor DarkYellow
        }

        $res.OutputStream.Close()
    }
} catch [System.Net.HttpListenerException] {
    ## Thrown on Ctrl+C — suppress the noise
} finally {
    if ($listener.IsListening) { $listener.Stop() }
    Write-Host ""
    Write-Host "  Server stopped." -ForegroundColor Yellow
    Write-Host ""
}
