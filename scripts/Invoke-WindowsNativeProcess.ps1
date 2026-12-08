# Execute AutoHotkey / Ahk2Exe as an actual child process, not as a PowerShell
# GUI-app pipeline. Wait for termination and read the process's own exit code.
# This file only declares a function; dot-source it from build/test scripts.
function Invoke-CasterNativeProcess {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$FilePath,
        [Parameter(Mandatory = $true)][string[]]$Arguments,
        [Parameter(Mandatory = $true)][string]$WorkingDirectory,
        [ValidateRange(1, 3600)][int]$TimeoutSeconds = 120
    )

    $start = [System.Diagnostics.ProcessStartInfo]::new()
    $start.FileName = $FilePath
    $start.WorkingDirectory = $WorkingDirectory
    $start.UseShellExecute = $false
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $start.CreateNoWindow = $true
    foreach ($argument in $Arguments) {
        # ArgumentList preserves quoting even when the repository path has spaces.
        [void]$start.ArgumentList.Add($argument)
    }

    $process = [System.Diagnostics.Process]::new()
    $process.StartInfo = $start
    try {
        if (-not $process.Start()) {
            throw "Could not start $FilePath"
        }

        # Read both pipes concurrently to avoid blocking when a child writes a
        # lot to stderr while stdout is being consumed (or vice versa).
        $outTask = $process.StandardOutput.ReadToEndAsync()
        $errTask = $process.StandardError.ReadToEndAsync()
        $timedOut = -not $process.WaitForExit($TimeoutSeconds * 1000)
        if ($timedOut) {
            try { $process.Kill($true) }
            catch { Write-Warning "Could not terminate process tree: $_" }
            [void]$process.WaitForExit(5000)
        }
        # A terminated process normally closes both pipes immediately. Bound
        # the drain in case a descendant inherited an open pipe.
        $reads = [System.Threading.Tasks.Task[]]@($outTask, $errTask)
        if (-not [System.Threading.Tasks.Task]::WaitAll($reads, 5000)) {
            Write-Warning "Timed out draining child output: $FilePath"
        }
        foreach ($read in $reads) {
            if ($read.IsCompletedSuccessfully) {
                $outputText = $read.GetAwaiter().GetResult()
                if ($outputText) { Write-Host $outputText.TrimEnd() }
            }
        }
        if ($timedOut) {
            throw "Process timed out after $TimeoutSeconds seconds: $FilePath $($Arguments -join ' ')"
        }
        return [int]$process.ExitCode
    } finally {
        $process.Dispose()
    }
}
