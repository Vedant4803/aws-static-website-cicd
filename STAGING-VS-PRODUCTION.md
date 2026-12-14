# 🔄 STAGING VS PRODUCTION - COMPLETE GUIDE

## 📋 TABLE OF CONTENTS
1. [What's The Difference?](#whats-the-difference)
2. [When To Use Each](#when-to-use-each)
3. [Deployment Workflow](#deployment-workflow)
4. [Commands Reference](#commands-reference)
5. [For Exam Demonstration](#for-exam-demonstration)

---

## 🎯 WHAT'S THE DIFFERENCE?

### **STAGING (Test Environment)**
- **Purpose:** Test changes before going live
- **Branch:** `staging`
- **URL:** https://d16rg9xcky2cfe.cloudfront.net
- **S3 Bucket:** `uc11-static-cicd-646982812863-ap-south-1-staging`
- **CloudFront ID:** `d16rg9xcky2cfe`
- **Pipeline:** `uc11-static-cicd-staging-pipeline`
- **Who Uses:** Developers (you!)
- **Risk:** Low - only you see it
- **Updates:** Frequent (every code change)

### **PRODUCTION (Live Environment)**
- **Purpose:** Serve real users
- **Branch:** `main`
- **URL:** https://d2t1o7rn5gvvjo.cloudfront.net
- **S3 Bucket:** `uc11-static-cicd-646982812863-ap-south-1-prod`
- **CloudFront ID:** `d2t1o7rn5gvvjo`
- **Pipeline:** `uc11-static-cicd-production-pipeline`
- **Who Uses:** End users (teachers, students, public)
- **Risk:** High - everyone sees it
- **Updates:** Less frequent (after staging testing)

---

## 🔀 COMPLETE ISOLATION

Both environments are **completely separate**:

| Resource | Staging | Production | Shared? |
|----------|---------|------------|---------|
| S3 Bucket | ✓ | ✓ | ❌ No |
| CloudFront | ✓ | ✓ | ❌ No |
| CodePipeline | ✓ | ✓ | ❌ No |
| CodeBuild | ✓ | ✓ | ❌ No |
| IAM Role | ✓ | ✓ | ❌ No |
| Git Branch | staging | main | ❌ No |

**Security:** Staging IAM role CANNOT access production resources!

---

## 📝 WHEN TO USE EACH

### **Use STAGING when:**
- ✅ Testing new features
- ✅ Making code changes
- ✅ Experimenting with layout
- ✅ Demonstrating to teacher (safe!)
- ✅ Debugging issues
- ✅ Learning and practicing

### **Use PRODUCTION when:**
- ✅ Deploying tested features
- ✅ Releasing to real users
- ✅ Showing final version
- ✅ After staging approval
- ✅ Stable, working code only

### **⚠️ NEVER:**
- ❌ Test untested code in production
- ❌ Make changes directly to main branch
- ❌ Skip staging testing
- ❌ Deploy broken code to production

---

## 🔄 DEPLOYMENT WORKFLOW

### **Standard Workflow (Best Practice):**

```
1. Make changes locally
        ↓
2. Deploy to STAGING (test)
        ↓ (git push origin staging)
3. Test in staging environment
        ↓ (verify everything works)
4. If broken: Fix and repeat step 2
        ↓
5. If working: Deploy to PRODUCTION
        ↓ (merge staging → main)
6. Users see updated site
```

### **Visual Flow:**

```
Your Computer (Edit code)
       ↓
Staging Branch (staging)
       ↓
Staging Pipeline
       ↓
Staging Website (TEST HERE)
       ↓ (if working)
Main Branch (main)
       ↓
Production Pipeline
       ↓
Production Website (LIVE!)
```

---

## 💻 COMMANDS REFERENCE

### **DEPLOY TO STAGING (Use This For Demo):**

**Option 1: Interactive Script (Recommended)**
```powershell
.\deploy-staging.ps1
```

**Option 2: Simple Script**
```powershell
.\deploy-simple.ps1
```

**Option 3: Manual Commands**
```powershell
git checkout staging
git add -A
git commit -m "Demo changes"
git push origin staging
aws codepipeline start-pipeline-execution --name uc11-static-cicd-staging-pipeline --region ap-south-1
```

---

### **DEPLOY TO PRODUCTION:**

**Option 1: Production Script (Recommended)**
```powershell
.\deploy-production.ps1
```
This will:
- Switch to main branch
- Merge staging into main
- Push to GitHub
- Trigger production pipeline
- Ask for confirmation (safety!)

**Option 2: Manual Commands**
```powershell
# Switch to main
git checkout main

# Merge staging (brings all staging changes)
git merge staging -m "Deploy to production"

# Push to GitHub
git push origin main

# Trigger production pipeline
aws codepipeline start-pipeline-execution --name uc11-static-cicd-production-pipeline --region ap-south-1
```

---

## 🎓 FOR EXAM DEMONSTRATION

### **RECOMMENDED DEMO FLOW:**

**STEP 1: Show Both Environments (1 minute)**
```powershell
# Open staging
Start-Process "https://d16rg9xcky2cfe.cloudfront.net"

# Open production
Start-Process "https://d2t1o7rn5gvvjo.cloudfront.net"
```

**SAY TO TEACHER:**
> "I have two completely isolated environments. Staging for testing, Production for live users. Watch - I'll make a change, test it in staging, then promote to production."

---

**STEP 2: Deploy to Staging (3 minutes)**
```powershell
# Edit index.html, save
.\deploy-staging.ps1
# Choose: 1 (watch logs)
```

**SAY:**
> "Deploying to staging first - this is our test environment. If something breaks, only I see it, not real users."

**POINT OUT:**
- Staging URL updates
- Production URL unchanged (still old version)

---

**STEP 3: Show Isolation (1 minute)**

**SAY:**
> "Notice: Staging website updated, but production is still showing the old version. Complete isolation - staging changes don't affect production."

**SHOW:**
- Staging: New headline
- Production: Old headline

---

**STEP 4: Promote to Production (Optional - 3 minutes)**

If teacher asks to see production deployment:

```powershell
.\deploy-production.ps1
# Type: yes (to confirm)
# Choose: 1 (watch logs)
```

**SAY:**
> "Now promoting tested changes to production. This merges staging branch into main branch and deploys to production environment."

**POINT OUT:**
- Different pipeline executing
- Different S3 bucket
- Different CloudFront distribution

---

## 📊 COMPARISON TABLE

| Aspect | Staging | Production |
|--------|---------|------------|
| **Git Branch** | `staging` | `main` |
| **Deployment Script** | `.\deploy-staging.ps1` | `.\deploy-production.ps1` |
| **Website URL** | d16rg9xcky2cfe.cloudfront.net | d2t1o7rn5gvvjo.cloudfront.net |
| **Pipeline Name** | uc11-static-cicd-staging-pipeline | uc11-static-cicd-production-pipeline |
| **Build Project** | uc11-static-cicd-staging-build | uc11-static-cicd-production-build |
| **S3 Bucket** | ...staging | ...prod |
| **CloudWatch Logs** | /aws/codebuild/...staging-build | /aws/codebuild/...production-build |
| **IAM Role** | staging-build-role | production-build-role |
| **Update Frequency** | Very frequent | Less frequent |
| **Testing** | Required | Already tested |
| **Risk** | Low | High |
| **Audience** | Developers | End users |

---

## 🛡️ SECURITY & ISOLATION

### **IAM Role Permissions:**

**Staging Build Role CAN:**
- ✅ Read/write staging S3 bucket
- ✅ Invalidate staging CloudFront
- ✅ Write to staging CloudWatch logs

**Staging Build Role CANNOT:**
- ❌ Access production S3 bucket
- ❌ Invalidate production CloudFront
- ❌ Touch any production resources

**Result:** Even if you try to deploy to production from staging, AWS will deny permission!

---

## 🎯 TYPICAL SCENARIOS

### **Scenario 1: Normal Development**
```powershell
# 1. Make change
# Edit index.html

# 2. Test in staging
.\deploy-staging.ps1

# 3. Verify it works
Start-Process "https://d16rg9xcky2cfe.cloudfront.net"

# 4. Deploy to production
.\deploy-production.ps1
```

---

### **Scenario 2: Bug Found in Staging**
```powershell
# 1. Deploy to staging
.\deploy-staging.ps1

# 2. Website broken! 😱
# (But production still works fine ✓)

# 3. Fix the code locally

# 4. Deploy fixed version to staging
.\deploy-staging.ps1

# 5. Now it works!

# 6. Deploy to production
.\deploy-production.ps1
```

---

### **Scenario 3: Hotfix in Production**
```powershell
# 1. Make urgent fix locally

# 2. Test in staging
.\deploy-staging.ps1

# 3. Verify fix works

# 4. Immediately deploy to production
.\deploy-production.ps1
```

---

## 📸 WHAT TO SHOW TEACHER

### **Demonstrate Isolation:**

**Before Production Deploy:**
- Staging headline: "LIVE DEMO FOR PROF. SHARMA"
- Production headline: "Live CI/CD Demo Hello"
- **Point:** "Same codebase, different environments, complete isolation"

**After Production Deploy:**
- Staging headline: "LIVE DEMO FOR PROF. SHARMA"
- Production headline: "LIVE DEMO FOR PROF. SHARMA"
- **Point:** "Now both environments synchronized"

---

## 🎤 VIVA QUESTIONS

**Q: Why do you need two environments?**
**A:** "Staging for testing, production for users. If code breaks, it only breaks staging. Test in staging, verify it works, then promote to production. Industry standard practice."

**Q: Can staging accidentally affect production?**
**A:** "No. Completely isolated. Different S3 buckets, different CloudFront distributions, different IAM roles. Staging role has zero permissions to production resources. AWS enforces this."

**Q: How do you promote staging to production?**
**A:** "Merge staging branch into main branch, push to GitHub, trigger production pipeline. Tested code from staging becomes production code."

**Q: What if you need to rollback production?**
**A:** "Three options: 1) Revert Git commit and redeploy, 2) Restore previous S3 version (versioning enabled), 3) Merge older working commit to main and redeploy."

**Q: Why not just have one environment?**
**A:** "Risk. With one environment, every change goes straight to users. No testing. Bug goes live immediately. With staging, bugs caught before users see them."

---

## ⚡ QUICK COMMANDS CHEAT SHEET

```powershell
# STAGING
.\deploy-staging.ps1                              # Deploy to staging
Start-Process "https://d16rg9xcky2cfe.cloudfront.net"  # Open staging

# PRODUCTION
.\deploy-production.ps1                           # Deploy to production
Start-Process "https://d2t1o7rn5gvvjo.cloudfront.net"  # Open production

# CHECK STATUS
# Staging pipeline
aws codepipeline get-pipeline-state --name uc11-static-cicd-staging-pipeline --region ap-south-1

# Production pipeline
aws codepipeline get-pipeline-state --name uc11-static-cicd-production-pipeline --region ap-south-1

# LOGS
# Staging logs
aws logs tail /aws/codebuild/uc11-static-cicd-staging-build --follow --region ap-south-1

# Production logs
aws logs tail /aws/codebuild/uc11-static-cicd-production-build --follow --region ap-south-1
```

---

## ✅ BEST PRACTICES

1. ✅ **Always deploy to staging first**
2. ✅ **Test thoroughly in staging**
3. ✅ **Only deploy working code to production**
4. ✅ **Keep staging and production in sync** (merge regularly)
5. ✅ **Use scripts** (less error-prone than manual)
6. ✅ **Review before production deploy**
7. ✅ **Have rollback plan ready**

---

## 🎓 FOR YOUR EXAM

**Show staging deployment** - This is enough for a complete demo!
- Demonstrates CI/CD
- Shows AWS services
- Proves automation works
- Safe (won't break anything)

**Optionally show production** - Only if teacher asks:
- Shows multi-environment architecture
- Demonstrates promotion workflow
- Proves isolation works

**Key Point:** You understand both environments, can deploy to both, and know when to use each!

---

## 📌 REMEMBER

**Staging = Safe playground for testing**
**Production = Serious business for users**

**You have full control over both! 🚀**
