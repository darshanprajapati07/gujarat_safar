# Gujarat Safar - auto-save to GitHub.
# Run every 30 minutes by the Windows scheduled task "GujaratSafarAutoPush".
# Commits only when something changed, then pushes main to origin.
# Log: .git/auto_push.log (not tracked by git)

$repo = Split-Path -Parent $PSScriptRoot
Set-Location $repo
$log = Join-Path $repo '.git\auto_push.log'
$stamp = Get-Date -Format 'yyyy-MM-dd HH:mm'

try {
    $changes = git status --porcelain
    if ($changes) {
        git add -A | Out-Null
        git commit -q -m "Auto-save: $stamp" | Out-Null
        Add-Content $log "$stamp committed $(@($changes).Count) changed file(s)"
    }
    $ahead = git rev-list --count origin/main..main 2>$null
    if (-not $ahead -or [int]$ahead -gt 0) {
        $out = git push -q origin main 2>&1
        if ($LASTEXITCODE -eq 0) { Add-Content $log "$stamp pushed" }
        else { Add-Content $log "$stamp PUSH FAILED: $out" }
    }
} catch {
    Add-Content $log "$stamp ERROR: $_"
}
