# Setup Symlinks for Claude Worktrees
# This script creates symlinks from .claude-worktrees to actual repos in C:\GIT
# Run as Administrator!

param(
    [switch]$DryRun = $false,
    [switch]$Force = $false
)

$ErrorActionPreference = "Stop"

$worktreesRoot = "C:\Users\Cristian.Mihailescu\.claude-worktrees"
$gitRoot = "C:\GIT"

# Mapping of worktree folders to their C:\GIT repo names
$repoMappings = @{
    "Titan.SingleCustomerPortal" = "Titan.SingleCustomerPortal"
    "Titan.SingleCustomerPortal.BFF.Common" = "Titan.SingleCustomerPortal.BFF.Common"
    "Titan.SingleCustomerPortal.CICD.Templates" = "Titan.SingleCustomerPortal.CICD.Templates"
    "Titan.SingleCustomerPortal.Configs" = "Titan.SingleCustomerPortal.Configs"
    "Titan.SingleCustomerPortal.Contacts" = "Titan.SingleCustomerPortal.Contacts"
    "Titan.SingleCustomerPortal.Inbox" = "Titan.SingleCustomerPortal.Inbox"
    "Titan.SingleCustomerPortal.MessageHub" = "Titan.SingleCustomerPortal.MessageHub"
    "Titan.SingleCustomerPortal.Reports" = "Titan.SingleCustomerPortal.Reports"
    "Titan.SingleCustomerPortal.TemplateManager" = "Titan.SingleCustomerPortal.TemplateManager"
    "Titan.SingleCustomerPortal.UI.Common" = "Titan.SingleCustomerPortal.UI.Common"
    "Titan.SingleCustomerPortal.UI.Components" = "Titan.SingleCustomerPortal.UI.Components"
}

# Items to skip (these are context files that should stay in worktrees)
$skipItems = @(
    "CLAUDE.md",
    "CLAUDE.local",
    "CLAUDE.local.example",
    ".claude",
    "docs",
    "specs"
)

function Write-Action {
    param([string]$Message, [string]$Color = "Cyan")
    Write-Host $Message -ForegroundColor $Color
}

function Create-Symlink {
    param(
        [string]$LinkPath,
        [string]$TargetPath,
        [bool]$IsDirectory
    )

    if ($DryRun) {
        $type = if ($IsDirectory) { "DIR " } else { "FILE" }
        Write-Action "[DRY-RUN] Would create $type symlink: $LinkPath -> $TargetPath" "Yellow"
        return
    }

    if (Test-Path $LinkPath) {
        $item = Get-Item $LinkPath -Force
        if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
            Write-Action "  Symlink already exists: $LinkPath" "Gray"
            return
        }

        if (-not $Force) {
            Write-Action "  WARNING: Path exists and is not a symlink: $LinkPath (use -Force to overwrite)" "Red"
            return
        }

        Write-Action "  Removing existing item: $LinkPath" "Yellow"
        Remove-Item $LinkPath -Recurse -Force
    }

    if ($IsDirectory) {
        New-Item -ItemType SymbolicLink -Path $LinkPath -Target $TargetPath | Out-Null
    } else {
        New-Item -ItemType SymbolicLink -Path $LinkPath -Target $TargetPath | Out-Null
    }
    Write-Action "  Created symlink: $LinkPath -> $TargetPath" "Green"
}

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin -and -not $DryRun) {
    Write-Host "ERROR: This script requires Administrator privileges to create symlinks." -ForegroundColor Red
    Write-Host "Please run PowerShell as Administrator and try again." -ForegroundColor Red
    Write-Host "Or use -DryRun to see what would be created." -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Claude Worktrees Symlink Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if ($DryRun) {
    Write-Host "[DRY-RUN MODE] No changes will be made." -ForegroundColor Yellow
    Write-Host ""
}

foreach ($worktree in $repoMappings.Keys) {
    $worktreePath = Join-Path $worktreesRoot $worktree
    $repoName = $repoMappings[$worktree]
    $repoPath = Join-Path $gitRoot $repoName

    Write-Host ""
    Write-Action "Processing: $worktree"

    # Check if worktree folder exists
    if (-not (Test-Path $worktreePath)) {
        Write-Action "  SKIP: Worktree folder does not exist: $worktreePath" "Yellow"
        continue
    }

    # Check if repo exists
    if (-not (Test-Path $repoPath)) {
        Write-Action "  SKIP: Repo does not exist: $repoPath" "Yellow"
        continue
    }

    # Get all items in the repo
    $repoItems = Get-ChildItem -Path $repoPath -Force

    foreach ($item in $repoItems) {
        $itemName = $item.Name

        # Skip items that should stay in worktrees
        if ($skipItems -contains $itemName) {
            Write-Action "  Skipping (context file): $itemName" "Gray"
            continue
        }

        $linkPath = Join-Path $worktreePath $itemName
        $targetPath = $item.FullName
        $isDir = $item.PSIsContainer

        Create-Symlink -LinkPath $linkPath -TargetPath $targetPath -IsDirectory $isDir
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Setup Complete!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if ($DryRun) {
    Write-Host "This was a dry run. To apply changes, run without -DryRun flag:" -ForegroundColor Yellow
    Write-Host "  .\setup-symlinks.ps1" -ForegroundColor White
    Write-Host ""
    Write-Host "If you need to overwrite existing non-symlink items, use:" -ForegroundColor Yellow
    Write-Host "  .\setup-symlinks.ps1 -Force" -ForegroundColor White
}
