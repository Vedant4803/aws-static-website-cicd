# 🔧 FIX AUTO-TRIGGER FOR GITHUB PUSHES

## Problem:
Pipeline doesn't automatically trigger when you `git push origin staging`

## Root Cause:
GitHub App (AWS Connector) needs proper repository access configuration

---

## ✅ SOLUTION (5 Minutes)

### **STEP 1: Configure GitHub App Access**

1. **Open GitHub App Settings:**
   - Go to: https://github.com/settings/installations
   - Find: **"AWS Connector for GitHub"**
   - Click: **"Configure"** button

2. **Grant Repository Access:**
   - Scroll to: **"Repository access"** section
   - Select: **"Only select repositories"**
   - Click: **"Select repositories"** dropdown
   - Check: ✅ **"aws-static-website-cicd"**
   - Click: **"Save"** button at bottom

---

### **STEP 2: Verify Webhook Created**

1. **Check Repository Webhooks:**
   - Go to: https://github.com/Vedant4803/aws-static-website-cicd/settings/hooks
   - You should see: A webhook with URL containing **"amazonaws.com"**
   - Status should show: **Green checkmark** ✅

2. **If No Webhook or Red X:**
   - Go back to Step 1
   - Remove and re-add the repository
   - Save again

---

### **STEP 3: Test Auto-Trigger**

Run this test in PowerShell:

```powershell
# Navigate to project
cd C:\Users\Vedant\Desktop\uc11-static-website-cicd

# Make a small change
git checkout staging
Add-Content -Path "site\index.html" -Value "`n<!-- Test auto-trigger -->"

# Commit
git add site\index.html
git commit -m "Test: Auto-trigger at $(Get-Date -Format 'HH:mm:ss')"

# Push
git push origin staging

# Wait 10 seconds
Write-Host "Waiting 10 seconds for webhook..."
Start-Sleep -Seconds 10

# Check if pipeline started
aws codepipeline list-pipeline-executions `
  --pipeline-name uc11-static-cicd-staging-pipeline `
  --region ap-south-1 `
  --max-items 1 `
  --query "pipelineExecutionSummaries[0].[pipelineExecutionId,status,startTime]" `
  --output table
```

**Expected Result:**
- You should see a NEW execution that started in the last minute
- Status: "InProgress" or "Succeeded"

---

### **STEP 4: If Still Not Working**

**Delete and Recreate Connection:**

```powershell
# 1. Delete existing connection (via AWS Console)
# Go to: https://ap-south-1.console.aws.amazon.com/codesuite/settings/connections
# Select: uc11-static-cicd-github
# Click: Delete

# 2. Update terraform to recreate connection
cd C:\Users\Vedant\Desktop\uc11-static-website-cicd\terraform

# 3. Recreate the connection
terraform apply -target=aws_codestarconnections_connection.github -auto-approve

# 4. Authorize in AWS Console (will show PENDING)
# Click: "Update pending connection"
# Authorize GitHub
# Select repository: aws-static-website-cicd

# 5. Update pipelines to use new connection
terraform apply -auto-approve
```

---

## 🎯 ALTERNATIVE: Use Manual Trigger (Quick Demo Solution)

If you need to demo NOW and don't have time to fix webhooks:

**Create a quick trigger script:**

```powershell
# Save as: deploy-staging.ps1

cd C:\Users\Vedant\Desktop\uc11-static-website-cicd

# Commit any changes
git add -A
git commit -m "Live demo at $(Get-Date -Format 'HH:mm:ss')"

# Push to GitHub
git push origin staging

# Manually trigger pipeline
Write-Host "Triggering AWS Pipeline..." -ForegroundColor Yellow
$execId = aws codepipeline start-pipeline-execution `
  --name uc11-static-cicd-staging-pipeline `
  --region ap-south-1 `
  --query "pipelineExecutionId" `
  --output text

Write-Host "Pipeline started: $execId" -ForegroundColor Green

# Open pipeline in browser
Start-Process "https://ap-south-1.console.aws.amazon.com/codesuite/codepipeline/pipelines/uc11-static-cicd-staging-pipeline/view"

# Watch logs
Write-Host "Watching build logs..." -ForegroundColor Yellow
Start-Sleep -Seconds 15
aws logs tail /aws/codebuild/uc11-static-cicd-staging-build --follow --region ap-south-1 --since 2m
```

**Usage for demo:**
```powershell
.\deploy-staging.ps1
```

---

## 🔍 DIAGNOSTIC COMMANDS

**Check connection status:**
```powershell
aws codestar-connections get-connection `
  --connection-arn "arn:aws:codestar-connections:ap-south-1:646982812863:connection/97357b2e-661b-4123-99e2-ad21e6bdc2d9" `
  --region ap-south-1 `
  --query "Connection.ConnectionStatus"
```
**Should return:** `"AVAILABLE"`

**Check pipeline trigger configuration:**
```powershell
aws codepipeline get-pipeline `
  --name uc11-static-cicd-staging-pipeline `
  --region ap-south-1 `
  --query "pipeline.stages[0].actions[0].configuration.DetectChanges"
```
**Should return:** `"true"`

**Check recent pipeline executions:**
```powershell
aws codepipeline list-pipeline-executions `
  --pipeline-name uc11-static-cicd-staging-pipeline `
  --region ap-south-1 `
  --max-items 3
```
**Should show:** Recent executions with trigger type "Webhook" (not "StartPipelineExecution")

---

## ✅ SUCCESS INDICATORS

After fix, you should see:

1. **GitHub Webhooks Page:**
   - Webhook URL containing "amazonaws.com"
   - Green checkmark ✅
   - Recent deliveries showing 200 OK

2. **After Git Push:**
   - Pipeline starts within 10-30 seconds
   - Trigger type shows "Webhook" (not manual)

3. **Pipeline Executions:**
   - New execution appears automatically
   - sourceRevisions shows correct commit

---

## 📞 QUICK HELP

**If GitHub App not found:**
- AWS may have created app under different account
- Check: https://github.com/settings/apps
- Look for apps from AWS

**If webhook fails (Red X):**
- GitHub may be blocking AWS IPs
- Check repository Settings → Webhooks → Recent Deliveries
- Look for error messages

**If nothing works:**
- Use manual trigger method (alternative above)
- Still demonstrates CI/CD for exam
- Just say "triggered via AWS CLI" in demo

---

## ⏱️ TIME ESTIMATE

- **Quick Fix (Step 1-3):** 5 minutes
- **Full Recreate (Step 4):** 15 minutes
- **Manual trigger script:** 2 minutes (always works)

---

**For exam demo, manual trigger is perfectly acceptable!**
Still shows understanding of CI/CD, AWS services, and pipeline management.
