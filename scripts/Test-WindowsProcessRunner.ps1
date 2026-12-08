# Smoke test the exit-code handling independently of AutoHotkey. Windows CI only.
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
. (Join-Path $PSScriptRoot 'Invoke-WindowsNativeProcess.ps1')
$pwsh = (Get-Command pwsh -ErrorAction Stop).Source

$ok = Invoke-CasterNativeProcess -FilePath $pwsh -Arguments @('-NoProfile', '-NonInteractive', '-Command', '[Console]::WriteLine("PASS native process stdout"); exit 0') -WorkingDirectory $repo -TimeoutSeconds 30
if ($ok -ne 0) { throw "Native-process probe should return 0, got $ok" }

$failed = Invoke-CasterNativeProcess -FilePath $pwsh -Arguments @('-NoProfile', '-NonInteractive', '-Command', '[Console]::Error.WriteLine("EXPECTED probe stderr"); exit 23') -WorkingDirectory $repo -TimeoutSeconds 30
if ($failed -ne 23) { throw "Native-process probe should return 23, got $failed" }
# Verify diagnostics survive the exception path, including both output pipes.
$messages = [System.Collections.Generic.List[string]]::new()
$timeoutMessage = ''
$child = '[Console]::WriteLine("before timeout stdout"); [Console]::Error.WriteLine("before timeout stderr"); Start-Sleep -Seconds 60'
try {
    Invoke-CasterNativeProcess -FilePath $pwsh -Arguments @('-NoProfile', '-NonInteractive', '-Command', $child) -WorkingDirectory $repo -TimeoutSeconds 8 6>&1 |
        ForEach-Object { $messages.Add([string]$_) }
} catch {
    $timeoutMessage = $_.Exception.Message
}
if ($timeoutMessage -notlike 'Process timed out after 8 seconds:*' -or
    -not $messages.Contains('before timeout stdout') -or -not $messages.Contains('before timeout stderr')) {
    throw "Timeout probe failed: $timeoutMessage / $($messages -join ' | ')"
}
Write-Host 'PASS native process exit codes and timeout diagnostics.'
