# UC11 CI/CD - Deploy to Production
# This deploys from main branch to production environment

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  DEPLOYING TO PRODUCTION" -ForegroundColor Red
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "WARNING: This deploys to PRODUCTION!" -ForegroundColor Yellow
Write-Host "Make sure changes are tested in staging first." -ForegroundColor Yellow
Write-Host ""

$confirm = Read-Host "Continue with production deployment? (yes/no)"
if ($confirm -ne "yes") {
    Write-Host "Production deployment cancelled." -ForegroundColor Yellow
    exit 0
}

# Navigate to project directory
$projectPath = "C:\Users\Vedant\Desktop\uc11-static-website-cicd"
Set-Location $projectPath

# Switch to main branch
Write-Host ""
Write-Host "Switching to main branch..." -ForegroundColor Cyan
git checkout main

if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to checkout main branch" -ForegroundColor Red
    exit 1
}

Write-Host "On main branch" -ForegroundColor Green
Write-Host ""

# Merge staging into main
Write-Host "Merging staging into main..." -ForegroundColor Cyan
git merge staging -m "Deploy to production: Merge staging at $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"

if ($LASTEXITCODE -ne 0) {
    Write-Host "Merge failed - resolve conflicts first" -ForegroundColor Red
    exit 1
}

Write-Host "Staging merged into main" -ForegroundColor Green
Write-Host ""

# Push to GitHub
Write-Host "Pushing to GitHub main branch..." -ForegroundColor Cyan
git push origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host "Pushed to GitHub" -ForegroundColor Green
} else {
    Write-Host "Push failed" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Manually trigger production pipeline
Write-Host "Triggering AWS Production Pipeline..." -ForegroundColor Cyan
$execId = aws codepipeline start-pipeline-execution --name uc11-static-cicd-production-pipeline --region ap-south-1 --query "pipelineExecutionId" --output text

if ($LASTEXITCODE -eq 0) {
    Write-Host "Production pipeline started: $execId" -ForegroundColor Green
} else {
    Write-Host "Pipeline trigger failed" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Open production pipeline in browser
Write-Host "Opening production pipeline in AWS Console..." -ForegroundColor Cyan
Start-Process "https://ap-south-1.console.aws.amazon.com/codesuite/codepipeline/pipelines/uc11-static-cicd-production-pipeline/view"
Write-Host ""

# Wait for build to start
Write-Host "Waiting for build to start (15 seconds)..." -ForegroundColor Yellow
Start-Sleep -Seconds 15
Write-Host ""

# Show pipeline status
Write-Host "Production Pipeline Status:" -ForegroundColor Cyan
aws codepipeline get-pipeline-state --name uc11-static-cicd-production-pipeline --region ap-south-1 --query "stageStates[*].[stageName,latestExecution.status]" --output table
Write-Host ""

# Ask if user wants to watch logs
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "OPTIONS:" -ForegroundColor Yellow
Write-Host "  1. Watch production build logs (live)" -ForegroundColor White
Write-Host "  2. Open production website" -ForegroundColor White
Write-Host "  3. Exit" -ForegroundColor White
Write-Host ""
$choice = Read-Host "Enter choice (1-3)"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "Watching production build logs..." -ForegroundColor Cyan
        Write-Host "Press Ctrl+C to stop watching" -ForegroundColor Gray
        Write-Host ""
        aws logs tail /aws/codebuild/uc11-static-cicd-production-build --follow --region ap-south-1 --since 2m
    }
    "2" {
        Write-Host ""
        Write-Host "Opening production website..." -ForegroundColor Cyan
        Write-Host "URL: https://d2t1o7rn5gvvjo.cloudfront.net" -ForegroundColor White
        Write-Host ""
        Write-Host "Press Ctrl+Shift+R in browser for hard refresh!" -ForegroundColor Yellow
        Write-Host ""
        Start-Process "https://d2t1o7rn5gvvjo.cloudfront.net"
    }
    default {
        Write-Host ""
        Write-Host "Production deployment initiated!" -ForegroundColor Green
        Write-Host "Pipeline will complete in ~2 minutes" -ForegroundColor Gray
        Write-Host "Production URL: https://d2t1o7rn5gvvjo.cloudfront.net" -ForegroundColor Cyan
        Write-Host ""
    }
}

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  PRODUCTION DEPLOY COMPLETE" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Switch back to staging for future work
Write-Host "Switching back to staging branch for future development..." -ForegroundColor Gray
git checkout staging
Write-Host "Ready for next staging changes" -ForegroundColor Green
Write-Host ""
