# LinkShift - delete a real directory tree SAFELY (used for the .bak copy).
#
# Two-phase delete: first strip any nested reparse points (shallow delete of
# the link itself), then remove the remaining real tree. This guarantees the
# recursive delete can never walk THROUGH a junction into data on another
# volume (the classic Remove-Item / Directory.Delete foot-gun).
#
# Args: $args[0] = B64(path)
# Out:  { ok, path, error, message }

# The temp copy lives alone in its folder: the app must write _lib.ps1
# next to this script. Fail with a machine-readable error instead of a
# bare CommandNotFoundException when it is missing.
$libPath = Join-Path $PSScriptRoot '_lib.ps1'
if (-not (Test-Path -LiteralPath $libPath)) {
    [Console]::Out.Write('{"ok":false,"error":"lib-missing","message":"_lib.ps1 was not written next to the script"}')
    exit 1
}
. $libPath

# If _lib.ps1 died partway (e.g. a throwing console-encoding setter),
# fail fast with a machine-readable error instead of a confusing
# CommandNotFoundException at the final Write-Json call.
if (-not (Get-Command 'Write-Json' -ErrorAction SilentlyContinue)) {
    [Console]::Out.Write('{"ok":false,"error":"lib-load-failed","message":"_lib.ps1 failed to load"}')
    exit 1
}

# Maps common .NET delete failures to short English reasons; unknown ones
# fall back to a language-independent Windows error code (0x8007xxxx).
function Get-DeleteReason($ex) {
    switch ($ex.HResult) {
        -2147024891 { return 'Access is denied' }                                          # 0x80070005
        -2147024864 { return 'The file is in use by another process (sharing violation)' } # 0x80070020
        -2147024751 { return 'The directory is not empty' }                                # 0x80070091
        -2147024802 { return 'The directory name is invalid' }                             # 0x8007007B
    }
    return ('Windows error 0x{0:X8}' -f $ex.HResult)
}

$path = ConvertFrom-B64 $args[0]

try {
    if (Test-ReparsePoint $path) {
        Write-Json @{ ok = $false; path = $path; error = 'is-reparse-point'; message = 'Refusing to delete a reparse point with delete-dir; use remove-link.ps1' }
        return
    }

    $long = Get-LongPath $path
    if (-not [System.IO.Directory]::Exists($long)) {
        Write-Json @{ ok = $true; path = $path; alreadyGone = $true }
        return
    }

    # Phase 1: remove nested reparse points shallowly.
    $pending = New-Object 'System.Collections.Generic.List[string]'
    $stack = New-Object System.Collections.Stack
    $stack.Push($long)
    while ($stack.Count -gt 0) {
        $dir = [string]$stack.Pop()
        $pending.Add($dir)
        try {
            foreach ($f in [System.IO.Directory]::EnumerateFiles($dir)) {
                try {
                    $fi = New-Object System.IO.FileInfo($f)
                    if ($fi.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
                        [System.IO.File]::Delete($f)
                    }
                } catch { }
            }
            foreach ($d in [System.IO.Directory]::EnumerateDirectories($dir)) {
                try {
                    $di = New-Object System.IO.DirectoryInfo($d)
                    if ($di.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
                        [System.IO.Directory]::Delete($d, $false)
                    } else {
                        $stack.Push($d)
                    }
                } catch { }
            }
        } catch { }
    }

    # Phase 2: delete real directories bottom-up. Failures are collected,
    # not swallowed silently: the user needs the actual reason. Freshly
    # copied files are often held for a short while by antivirus/indexer
    # (sharing violation), so one retry pass with a short pause follows.
    $lastReason = ''
    $failed = New-Object 'System.Collections.Generic.List[string]'
    for ($i = $pending.Count - 1; $i -ge 0; $i--) {
        try { [System.IO.Directory]::Delete($pending[$i], $false) }
        catch {
            $lastReason = Get-DeleteReason $_.Exception
            $failed.Add($pending[$i])
        }
    }
    if ($failed.Count -gt 0) {
        Start-Sleep -Milliseconds 600
        for ($i = $failed.Count - 1; $i -ge 0; $i--) {
            try { [System.IO.Directory]::Delete($failed[$i], $false) }
            catch { $lastReason = Get-DeleteReason $_.Exception }
        }
    }

    if ([System.IO.Directory]::Exists($long)) {
        Write-Json @{ ok = $false; path = $path; error = 'partially-locked'; message = 'Some files could not be deleted (last error: ' + $lastReason + ')' }
    } else {
        Write-Json @{ ok = $true; path = $path }
    }
} catch {
    Write-Json @{
        ok        = $false
        path      = $path
        error     = 'exception'
        errorType = $_.Exception.GetType().FullName
        message   = $_.Exception.Message
    }
}
