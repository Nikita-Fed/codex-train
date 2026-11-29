#requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('WorkingTree', 'Commit', 'Branch')]
    [string]$Mode = 'WorkingTree',
    [string]$Repository = '.',
    [string]$Commit,
    [string]$Parent,
    [string]$Base,
    [string]$Target,
    [switch]$TipToTip
)

$ErrorActionPreference = 'Stop'
$git = (Get-Command git -CommandType Application).Source
$root = & $git --no-optional-locks -C $Repository rev-parse --show-toplevel
if ($LASTEXITCODE -ne 0) { throw 'Cannot resolve the repository root.' }

function Invoke-ReviewGit {
    & $git --no-optional-locks --no-pager -C $root @args
    if ($LASTEXITCODE -ne 0) { throw "Git failed: $($args[0]) (exit $LASTEXITCODE)." }
}

function Resolve-Commit([string]$Revision) {
    Invoke-ReviewGit rev-parse --verify --end-of-options "${Revision}^{commit}"
}

$diffFlags = @('--no-ext-diff', '--no-textconv', '--no-color', '--no-relative', '--no-exit-code')

switch ($Mode) {
    'WorkingTree' {
        if ($Commit -or $Parent -or $Base -or $Target -or $TipToTip) {
            throw 'WorkingTree mode accepts only Repository.'
        }
        $head = & $git --no-optional-locks -C $root rev-parse --verify --quiet 'HEAD^{commit}'
        if ($LASTEXITCODE -eq 0) {
            "=== Tracked changes against $head ==="
            Invoke-ReviewGit diff @diffFlags $head --
        } elseif ($LASTEXITCODE -ne 1) {
            throw 'Cannot resolve HEAD.'
        }
        '=== Staged changes ==='
        Invoke-ReviewGit diff --cached @diffFlags --
        '=== Unstaged changes ==='
        Invoke-ReviewGit diff @diffFlags --
        '=== Untracked paths ==='
        Invoke-ReviewGit ls-files --others --exclude-standard
    }
    'Commit' {
        if (-not $Commit -or $Base -or $Target -or $TipToTip) {
            throw 'Commit mode requires Commit and accepts an optional Parent.'
        }
        $targetId = Resolve-Commit $Commit
        $ancestry = (Invoke-ReviewGit rev-list --parents -n 1 $targetId) -split ' '
        if ($Parent) {
            $baseId = Resolve-Commit $Parent
            if ($baseId -eq $targetId -or $baseId -notin $ancestry) {
                throw 'Parent must identify a direct parent of Commit.'
            }
        } elseif ($ancestry.Count -gt 2) {
            throw 'Merge commit requires an explicit Parent.'
        } elseif ($ancestry.Count -eq 2) {
            $baseId = $ancestry[1]
        }
        if ($baseId) {
            "=== Commit $baseId -> $targetId ==="
            Invoke-ReviewGit diff @diffFlags $baseId $targetId --
        } else {
            "=== Root commit $targetId ==="
            Invoke-ReviewGit diff-tree --root --no-commit-id -r -p @diffFlags $targetId --
        }
    }
    'Branch' {
        if (-not $Base -or -not $Target -or $Commit -or $Parent) {
            throw 'Branch mode requires Base and Target and accepts TipToTip.'
        }
        $baseTip = Resolve-Commit $Base
        $targetId = Resolve-Commit $Target
        $baseId = $baseTip
        if (-not $TipToTip) {
            $mergeBases = @(Invoke-ReviewGit merge-base --all $baseTip $targetId)
            if ($mergeBases.Count -ne 1) { throw 'Multiple merge bases. Specify a comparison baseline.' }
            $baseId = $mergeBases[0]
        }
        "=== Branch base tip $baseTip, comparison $baseId -> $targetId ==="
        Invoke-ReviewGit diff @diffFlags $baseId $targetId --
    }
}
