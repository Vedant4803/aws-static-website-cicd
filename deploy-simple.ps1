# SUPER SIMPLE DEPLOY SCRIPT
# Just commits, pushes, and triggers pipeline

Write-Host "Deploying to staging..." -ForegroundColor Green

# Go to project
cd C:\Users\Vedant\Desktop\uc11-static-website-cicd

# Switch to staging
git checkout staging

# Commit changes
git add -A
git commit -m "Demo at $(Get-Date -Format 'HH:mm:ss')"

# Push to GitHub
git push origin staging

# Trigger pipeline
Write-Host "Triggering AWS pipeline..." -ForegroundColor Yellow
aws codepipeline start-pipeline-execution --name uc11-static-cicd-staging-pipeline --region ap-south-1

# Open pipeline
Start-Process "https://ap-south-1.console.aws.amazon.com/codesuite/codepipeline/pipelines/uc11-static-cicd-staging-pipeline/view"

# Watch logs
Write-Host ""
Write-Host "Waiting 15 seconds for build to start..." -ForegroundColor Cyan
Start-Sleep -Seconds 15

Write-Host ""
Write-Host "Now showing live logs (Press Ctrl+C to stop)..." -ForegroundColor Cyan
Write-Host ""

aws logs tail /aws/codebuild/uc11-static-cicd-staging-build --follow --region ap-south-1 --since 2m
