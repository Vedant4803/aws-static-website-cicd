# UC11 CI/CD - Quick Deploy to Staging
# This script commits, pushes, and manually triggers the pipeline

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  DEPLOYING TO STAGING" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Navigate to project directory
$projectPath = "C:\Users\Vedant\Desktop\uc11-static-website-cicd"
Set-Location $projectPath

# Check if on staging branch
$currentBranch = git branch --show-current
if ($currentBranch -ne "staging") {
    Write-Host "Switching to staging branch..." -ForegroundColor Yellow
    git checkout staging
}

Write-Host "On staging branch" -ForegroundColor Green
Write-Host ""

# Check for changes
$status = git status --porcelain
if ($status) {
    Write-Host "Uncommitted changes found:" -ForegroundColor Yellow
    git status --short
    Write-Host ""
    
    # Commit changes
    Write-Host "Committing changes..." -ForegroundColor Cyan
    git add -A
    $timestamp = Get-Date -Format "HH:mm:ss"
    git commit -m "Live demo at $timestamp"
    
    Write-Host "Changes committed" -ForegroundColor Green
    Write-Host ""
} else {
    Write-Host "No uncommitted changes" -ForegroundColor Gray
    Write-Host ""
}

# Push to GitHub
Write-Host "Pushing to GitHub..." -ForegroundColor Cyan
git push origin staging

if ($LASTEXITCODE -eq 0) {
    Write-Host "Pushed to GitHub" -ForegroundColor Green
} else {
    Write-Host "Push failed" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Manually trigger pipeline
Write-Host "Triggering AWS CodePipeline..." -ForegroundColor Cyan
$execId = aws codepipeline start-pipeline-execution --name uc11-static-cicd-staging-pipeline --region ap-south-1 --query "pipelineExecutionId" --output text

if ($LASTEXITCODE -eq 0) {
    Write-Host "Pipeline started: $execId" -ForegroundColor Green
} else {
    Write-Host "Pipeline trigger failed" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Open pipeline in browser
Write-Host "Opening pipeline in AWS Console..." -ForegroundColor Cyan
Start-Process "https://ap-south-1.console.aws.amazon.com/codesuite/codepipeline/pipelines/uc11-static-cicd-staging-pipeline/view"
Write-Host ""

# Wait for build to start
Write-Host "Waiting for build to start (15 seconds)..." -ForegroundColor Yellow
Start-Sleep -Seconds 15
Write-Host ""

# Show pipeline status
Write-Host "Pipeline Status:" -ForegroundColor Cyan
aws codepipeline get-pipeline-state --name uc11-static-cicd-staging-pipeline --region ap-south-1 --query "stageStates[*].[stageName,latestExecution.status]" --output table
Write-Host ""

# Ask if user wants to watch logs
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "OPTIONS:" -ForegroundColor Yellow
Write-Host "  1. Watch build logs (live)" -ForegroundColor White
Write-Host "  2. Open staging website" -ForegroundColor White
Write-Host "  3. Exit" -ForegroundColor White
Write-Host ""
$choice = Read-Host "Enter choice (1-3)"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "Watching live build logs..." -ForegroundColor Cyan
        Write-Host "Press Ctrl+C to stop watching" -ForegroundColor Gray
        Write-Host ""
        aws logs tail /aws/codebuild/uc11-static-cicd-staging-build --follow --region ap-south-1 --since 2m
    }
    "2" {
        Write-Host ""
        Write-Host "Opening staging website..." -ForegroundColor Cyan
        Write-Host "URL: https://d16rg9xcky2cfe.cloudfront.net" -ForegroundColor White
        Write-Host ""
        Write-Host "Press Ctrl+Shift+R in browser for hard refresh!" -ForegroundColor Yellow
        Write-Host ""
        Start-Process "https://d16rg9xcky2cfe.cloudfront.net"
    }
    default {
        Write-Host ""
        Write-Host "Deployment initiated!" -ForegroundColor Green
        Write-Host "Pipeline will complete in ~2 minutes" -ForegroundColor Gray
        Write-Host "Website: https://d16rg9xcky2cfe.cloudfront.net" -ForegroundColor Cyan
        Write-Host ""
    }
}

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  DEPLOY SCRIPT COMPLETE" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
