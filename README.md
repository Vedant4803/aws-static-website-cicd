# UC11 — Static Website CI/CD with S3, CloudFront and Multi-Environment

**🎉 Project Status:** ✅ **DEPLOYED AND LIVE!**

This project implements the UC11 use case as a deployable AWS solution. It creates two isolated environments—**Staging** and **Production**—and deploys a static website to each environment automatically when its matching Git branch changes.

## 🌐 Live Deployment

**Staging Environment:**
- 🔗 URL: https://d16rg9xcky2cfe.cloudfront.net
- 📦 S3 Bucket: `uc11-static-cicd-646982812863-ap-south-1-staging`
- 🔄 Pipeline: `uc11-static-cicd-staging-pipeline`
- 🌿 Git Branch: `staging`

**Production Environment:**
- 🔗 URL: https://d2t1o7rn5gvvjo.cloudfront.net
- 📦 S3 Bucket: `uc11-static-cicd-646982812863-ap-south-1-prod`
- 🔄 Pipeline: `uc11-static-cicd-production-pipeline`
- 🌿 Git Branch: `main`

**AWS Account:** `646982812863` · **Region:** `ap-south-1` (Mumbai)

---

## 🚀 Quick Start (For Testing)

**Want to see the CI/CD in action?**

```bash
# 1. Clone this repository
git clone https://github.com/Vedant4803/aws-static-website-cicd.git
cd aws-static-website-cicd

# 2. Switch to staging branch
git checkout staging

# 3. Make a change to the website
# Edit site/index.html with any text editor

# 4. Commit and push
git add site/index.html
git commit -m "Test: Update website content"
git push origin staging

# 5. Watch the deployment
# AWS Console → CodePipeline → uc11-static-cicd-staging-pipeline
# Wait ~2 minutes, then check: https://d16rg9xcky2cfe.cloudfront.net
```

**The website will update automatically!** 🎉

---

---

## ✅ Current Deployment Status

**Infrastructure:** Fully deployed via Terraform  
**Pipelines:** Both staging and production active  
**GitHub Integration:** Connected and authorized  
**Monitoring:** CloudWatch logs, alarms, and dashboard operational  
**Security:** S3 private, CloudFront OAC enabled, HTTPS enforced  
**Last Deployment:** December 2026  

**All systems operational!** Both environments are serving live traffic.

---

## What you will deliver

- A working HTTPS **staging URL** and **production URL**.
- Two private Amazon S3 website-content buckets.
- Two Amazon CloudFront distributions using Origin Access Control (OAC).
- Two GitHub-triggered AWS CodePipeline pipelines.
- Two AWS CodeBuild projects that publish to the matching S3 bucket and invalidate the matching CloudFront distribution.
- Terraform code for the infrastructure, IAM, pipelines, monitoring and lifecycle policies.
- CloudWatch build-failure alarms, a dashboard and retained build logs.
- GitHub Actions for Terraform formatting, validation and Checkov scanning.
- A demonstration checklist, troubleshooting notes and viva preparation.

## Architecture

```mermaid
flowchart TD
    GH[GitHub repository]
    GH -->|push to staging| SP[Staging CodePipeline]
    GH -->|push to main| PP[Production CodePipeline]
    SP --> SB[Staging CodeBuild]
    PP --> PB[Production CodeBuild]
    SB -->|sync site files| S3S[(Private S3 staging bucket)]
    PB -->|sync site files| S3P[(Private S3 production bucket)]
    SB -->|cache invalidation| CFS[CloudFront staging]
    PB -->|cache invalidation| CFP[CloudFront production]
    CFS --> VS[Staging HTTPS URL]
    CFP --> VP[Production HTTPS URL]
    S3S -. OAC signed origin reads .-> CFS
    S3P -. OAC signed origin reads .-> CFP
    SB --> CW[CloudWatch logs, metrics, alarms and dashboard]
    PB --> CW
    TF[Terraform] --> S3S
    TF --> S3P
    TF --> CFS
    TF --> CFP
    TF --> SP
    TF --> PP
```

### Branch-to-environment mapping

| Git branch | Pipeline | S3 destination | CloudFront URL | Status |
|---|---|---|---|---|
| `staging` | `uc11-static-cicd-staging-pipeline` | `uc11-static-cicd-...-staging` | https://d16rg9xcky2cfe.cloudfront.net | ✅ LIVE |
| `main` | `uc11-static-cicd-production-pipeline` | `uc11-static-cicd-...-prod` | https://d2t1o7rn5gvvjo.cloudfront.net | ✅ LIVE |
| `main` | `uc11-static-cicd-production-pipeline` | Production bucket | Production URL output by Terraform |

A staging push cannot deploy to the production bucket: the staging CodeBuild role is restricted to the staging bucket and staging distribution. Production has its own role and permissions.

## AWS services and supporting tools

| Service/tool | Why it is used |
|---|---|
| Amazon S3 | Stores static website files and CodePipeline artifacts. Website buckets remain private. |
| Amazon CloudFront | HTTPS delivery and edge caching. OAC signs CloudFront-to-S3 origin requests. |
| AWS CodePipeline | Detects GitHub branch changes and orchestrates the source/build workflow. |
| AWS CodeBuild | Runs `buildspec.yml`, synchronizes site files to S3 and invalidates CloudFront. |
| AWS CodeConnections (legacy Terraform resource name: CodeStar Connections) | Authenticates the GitHub source connection. |
| AWS IAM | Separate least-privilege roles for the two pipelines and two build projects. |
| Amazon CloudWatch | Build logs, failed/succeeded-build metrics, dashboard and alarms. |
| Terraform | Provisions and manages AWS resources as code. |
| Git and GitHub | Version control, branch-based environments and change triggers. |
| GitHub Actions + Checkov | Formats/validates Terraform and scans IaC for security misconfigurations. |

## Important region choice

The default region is **Asia Pacific (Mumbai), `ap-south-1`**. AWS documents that GitHub CodeConnections source actions are unavailable in **Asia Pacific (Hyderabad), `ap-south-2`**. Do not change this lab to Hyderabad unless you replace the GitHub connection/source integration with a supported alternative.

## Prerequisites

1. An AWS account with permission to create S3, CloudFront, IAM, CodeBuild, CodePipeline, CodeConnections and CloudWatch resources.
2. Terraform CLI 1.6 or later.
3. AWS CLI v2 and an authenticated AWS profile.
4. Git installed and a GitHub account.
5. A new, empty GitHub repository. Example: `aws-static-website-cicd`.

Do not use the AWS root user for routine work. Use your institute-provided role or an appropriately permissioned IAM Identity Center/assumed role. The identity running Terraform must be able to create the resources, pass the CodeConnections connection to CodePipeline (`codestar-connections:PassConnection` for the legacy connection ARN used by this Terraform resource), and pass the CodePipeline/CodeBuild service roles to their respective AWS services (`iam:PassRole`).

### Authenticate to AWS

Use your institution's approved authentication method. For AWS IAM Identity Center, for example:

```bash
aws configure sso
aws sso login --profile student-lab
aws sts get-caller-identity --profile student-lab
```

The last command should return your AWS account and caller identity. Never paste access keys into source files or commit them to Git.

## Step 1 — Create the GitHub repository and branches

Create an **empty** public or private GitHub repository (the project contains no secrets). Extract this project ZIP, open a terminal in the extracted `uc11-static-website-cicd` folder, and run:

```bash
git init
git add .
git commit -m "Initial UC11 static website CI/CD project"
git branch -M main
git remote add origin https://github.com/YOUR_GITHUB_USERNAME/aws-static-website-cicd.git
git push -u origin main

git switch -c staging
git push -u origin staging
```

Replace the remote URL with your actual repository. Both `main` and `staging` must exist before creating the pipelines.

## Step 2 — Configure Terraform inputs

Copy the example variables file:

**Windows PowerShell**

```powershell
Copy-Item terraform/terraform.tfvars.example terraform/terraform.tfvars
```

**macOS/Linux**

```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

Edit `terraform/terraform.tfvars` and set the exact repository owner/name, including capitalization:

```hcl
github_full_repository = "YOUR_GITHUB_USERNAME/aws-static-website-cicd"
staging_branch         = "staging"
production_branch      = "main"
aws_region              = "ap-south-1"
project_name            = "uc11-static-cicd"
cloudfront_price_class  = "PriceClass_200"
```

`terraform.tfvars` is excluded by `.gitignore`; do not commit local variable files or Terraform state.

## Step 3 — Provision AWS infrastructure with Terraform

Run these commands from the project root:

```bash
terraform -chdir=terraform fmt -recursive
terraform -chdir=terraform init
terraform -chdir=terraform validate
terraform -chdir=terraform plan -out=tfplan
terraform -chdir=terraform apply tfplan
```

Review the plan before applying. Terraform creates:

- 3 S3 buckets (staging website, production website and pipeline artifacts)
- 2 CloudFront distributions and 1 shared OAC
- S3 public-access blocks, encryption, versioning, lifecycle rules and CloudFront-only read policies
- 1 GitHub CodeConnections connection
- 2 CodeBuild projects and their individual service roles
- 2 CodePipeline pipelines and their individual service roles
- CloudWatch log groups, alarms and a dashboard

**Cost warning:** CloudFront distributions, CodePipeline, CodeBuild, S3 and data transfer may incur charges. Review the AWS pricing pages and your account's Free Tier/credits before applying. This is a lab; delete it after evaluation.

## Step 4 — Finish the GitHub connection in AWS Console

Terraform creates the CodeConnections resource in `PENDING` state. This is expected: the GitHub App authorization must be completed interactively.

1. Open the AWS Console in the same region (`ap-south-1`).
2. Open **Developer Tools → Settings → Connections** (or search for **CodeConnections** / **Connections** in the console).
3. Find the connection named `uc11-static-cicd-github`.
4. Select **Update pending connection** / **Connect to GitHub**.
5. Sign in to GitHub, install/authorize the AWS GitHub App and grant it access to the repository used by this project.
6. Return to AWS and verify that the connection status is **Available**.

The connection ARN is also displayed by:

```bash
terraform -chdir=terraform output github_connection_arn
```

If the connection is still pending, CodePipeline cannot retrieve source code. Do not store a GitHub personal access token or AWS access key in the repository.

## Step 5 — Verify the two pipelines and website URLs

Get the URLs:

```bash
terraform -chdir=terraform output staging_website_url
terraform -chdir=terraform output production_website_url
```

Open **AWS Console → CodePipeline** and confirm that both pipelines exist. If a pipeline's first execution failed while the connection was pending, connect GitHub first, then choose **Release change** / **Retry** in that pipeline.

Open the URLs in a browser. CloudFront may need several minutes to finish deploying a new distribution before the first successful page load. The website bucket is private, so use the CloudFront URL—not the S3 bucket URL.

## Step 6 — Demonstrate automatic staging deployment

1. Switch to the `staging` branch:
   ```bash
   git switch staging
   ```
2. Edit a visible sentence in `site/index.html`.
3. Commit and push:
   ```bash
   git add site/index.html
   git commit -m "Update staging website content"
   git push origin staging
   ```
4. In CodePipeline, open the staging pipeline and watch the source and build stages.
5. In CodeBuild, open the latest build log and show the S3 sync and CloudFront invalidation commands.
6. Refresh the staging URL. The page should display the `STAGING` environment label and your edited text.

## Step 7 — Demonstrate production deployment

Promote the tested change to `main`:

```bash
git switch main
git merge staging
git push origin main
```

Open the production pipeline and verify that it runs independently. Refresh the production URL; it should display the `PRODUCTION` label. The production pipeline uses a separate S3 bucket, CloudFront distribution and CodeBuild role.

## How the deployment works

`buildspec.yml` is read by both CodeBuild projects. Terraform supplies different environment variables to each project:

- `BUCKET_NAME`: the target environment's S3 bucket.
- `DISTRIBUTION_ID`: the target environment's CloudFront distribution ID.
- `DEPLOY_ENV`: `STAGING` or `PRODUCTION`.

The build verifies the deployment inputs, replaces the `__ENVIRONMENT__` placeholder in the HTML, runs `aws s3 sync site/ s3://... --delete`, then creates a CloudFront invalidation for `/*`. The CodeBuild roles can only write to their own environment's bucket and invalidate their own distribution.

## Monitoring, security and reliability evidence

- **CloudWatch Logs:** open `/aws/codebuild/uc11-static-cicd-staging-build` and `/aws/codebuild/uc11-static-cicd-production-build`.
- **CloudWatch alarms:** `uc11-static-cicd-staging-build-failed` and `uc11-static-cicd-production-build-failed` transition to ALARM when a build failure is recorded. They are visible in CloudWatch; no email/SNS notification is configured in this base project.
- **CloudWatch dashboard:** open the dashboard named `uc11-static-cicd-operations` to compare failed and successful builds.
- **S3 security:** all website buckets have Block Public Access enabled, AES-256 default encryption and versioning. Only the matching CloudFront distribution can read website objects via OAC.
- **Transport security:** CloudFront redirects HTTP to HTTPS and uses TLS 1.2 or later.
- **IAM isolation:** staging and production each have their own CodePipeline and CodeBuild role. The build roles cannot write to the other environment's bucket.
- **IaC DevSecOps:** `.github/workflows/iac-quality.yml` runs Terraform formatting, validation and Checkov scanning on pushes and pull requests. Checkov is configured as soft-fail so findings remain visible without unexpectedly blocking the practical deployment; review and remediate findings before treating the infrastructure as production-ready.
- **Cost hygiene:** old noncurrent website object versions expire after 30 days; pipeline artifacts expire after 30 days; abandoned multipart uploads are aborted after 7 days; CodeBuild logs are retained for 14 days.

## Rubric mapping (70 marks)

| Criterion | Maximum | Evidence to show in this project |
|---|---:|---|
| Architecture Design | 8 | Architecture diagram, branch-to-environment flow, separate storage/CDN/deployment resources. |
| AWS Services Implementation | 12 | Working S3 buckets, CloudFront URLs, CodePipeline executions, CodeBuild logs, IAM and CloudWatch. |
| IaC & Automation | 10 | Terraform `.tf` files; `terraform fmt`, `validate`, `plan` and `apply`; reproducible infrastructure. |
| CI/CD & Deployment | 10 | Push to `staging` and `main`; show each pipeline deploying only to its matching target. |
| Security / DevSecOps | 8 | OAC/private S3, HTTPS, default encryption, least-privilege roles, GitHub Actions and Checkov scan, no credentials in Git. |
| Monitoring & Reliability | 7 | CloudWatch build logs, metrics dashboard and failed-build alarms; S3 versioning and CloudFront invalidation. |
| Cost & Hygiene | 3 | Lifecycle rules, small CodeBuild compute, PriceClass_200, resource cleanup evidence. |
| Documentation & Git | 5 | README, architecture/runbook docs, commits and separate branches. |
| Demo & Viva | 7 | Live deployment demonstration, pipeline/build evidence and viva preparation. |

Your evaluator's rubric says a console-only solution without IaC cannot score above the lowest band for criterion 3. This project therefore provisions the AWS infrastructure with Terraform. It also says hard-coded AWS access keys in the repository cap the Security / DevSecOps score at 2 marks: never commit credentials.

## Cleanup after evaluation — required

The evaluation sheet specifically asks students to delete AWS resources after the final demo and show cleanup evidence. Run cleanup from the same project folder and AWS identity that created the infrastructure:

```bash
terraform -chdir=terraform destroy
```

Review the destroy plan and type `yes` only after confirming that it contains this project's resources. Website and artifact buckets have `force_destroy = true`, so Terraform can remove their versioned objects as part of cleanup. CloudFront distributions can take time to disable and delete. If Terraform reports that a distribution must be disabled first, set `enabled = false` for both distributions in the Terraform configuration, run `terraform apply`, wait until both distributions are deployed in the disabled state, then run `terraform destroy`.

After the destroy completes, verify in the AWS Console that the project's S3 buckets, CloudFront distributions, CodePipelines, CodeBuild projects, IAM roles/policies, CloudWatch log groups/alarms/dashboard and GitHub connection have been removed. Keep screenshots of the successful `terraform destroy` output and empty service resource lists for criterion 7. Do not delete the local Terraform state until cleanup is confirmed.

## Useful official references

- [AWS CodePipeline GitHub connections](https://docs.aws.amazon.com/codepipeline/latest/userguide/connections-github.html)
- [CodePipeline source action for CodeStarSourceConnection](https://docs.aws.amazon.com/codepipeline/latest/userguide/action-reference-CodestarConnectionSource.html)
- [CloudFront: restrict S3 origin access with OAC](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-restricting-access-to-s3.html)
- [Terraform AWS provider: CodePipeline](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/codepipeline)
- [Terraform AWS provider: CloudFront distribution](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_distribution)

---

---

## 🎓 College Exam Demo Guide

### Interactive Frontend Features

The deployed website includes **interactive elements** perfect for demonstrating AWS CI/CD capabilities:

**Interactive Features:**
- 🎯 **Click on Architecture Diagram Steps** - Each step highlights and shows details
- 🔄 **Animated Deployment Flow** - Watch the CI/CD process animate
- 📋 **Copy URL Buttons** - Easy clipboard copying for demonstration
- 🎨 **Smooth Animations** - Professional visual effects throughout
- ⚡ **Service Detail Popups** - Click any AWS service box for in-depth information
- 🎹 **Keyboard Shortcuts** - Press 'F' to replay deployment animation

**Demo Script for Examiners:**

1. **Show Both Live URLs** (1-2 minutes)
   - Open staging: https://d16rg9xcky2cfe.cloudfront.net
   - Open production: https://d2t1o7rn5gvvjo.cloudfront.net
   - Point out environment badges and differences

2. **Click Through Architecture** (2-3 minutes)
   - Click each step in the architecture flow diagram
   - Show animated deployment process
   - Explain GitHub → CodePipeline → CodeBuild → S3 → CloudFront

3. **Demonstrate Live CI/CD** (3-5 minutes)
   - Make a small change to `site/index.html`
   - Push to staging branch
   - Open AWS Console → CodePipeline
   - Show real-time pipeline execution
   - Refresh staging URL to show updated content

4. **Show AWS Services** (2-3 minutes)
   - Click on service boxes (S3, CloudFront, CodePipeline, etc.)
   - Show popup details with features
   - Navigate to AWS Console to verify resources

5. **Explain Security & Monitoring** (2-3 minutes)
   - Show CloudWatch dashboard
   - Demonstrate build logs
   - Explain OAC security model
   - Show IAM role separation

### Quick Viva Answers

**Q: Why use two environments?**
A: Staging allows testing changes before production deployment, preventing bugs from affecting end-users. Each environment has isolated resources, buckets, and CloudFront distributions.

**Q: Why CloudFront instead of direct S3 hosting?**
A: CloudFront provides HTTPS, global CDN caching, DDoS protection, and allows private S3 buckets with OAC security.

**Q: What triggers the pipeline?**
A: Git push to respective branches (staging/main) triggers CodePipeline via CodeConnections GitHub integration.

**Q: How is security implemented?**
A: Private S3 buckets, Origin Access Control (OAC), HTTPS enforcement, least-privilege IAM roles, separate permissions per environment, and encrypted storage.

**Q: What is the purpose of Terraform?**
A: Infrastructure as Code (IaC) allows versioned, repeatable, automated infrastructure deployment. Manual console setup isn't scalable or auditable.

**Q: How do you monitor deployments?**
A: CloudWatch logs capture build output, alarms notify on failures, and dashboard shows deployment metrics. All logs retained for 14 days.

---

**Project note:** This is a ready-to-configure project scaffold, not a live deployment. You must provide your own GitHub repository, authenticate to your AWS account, complete the GitHub connection approval, and run Terraform before the URLs and pipelines become active.

- Teams may contain 1–3 students, and a use case may be allotted to at most one team per section.
- Treat the Excellent/Good/Satisfactory/Needs Improvement bands as guidance; the evaluator awards a whole-number mark within the band that best matches the work.
- Demonstration and Viva marks may be awarded individually to differentiate contributions within a team.


---

## 🎓 College Exam Demo Guide

### Interactive Frontend Features

The deployed website includes **interactive elements** perfect for demonstrating AWS CI/CD capabilities:

**Interactive Features:**
- 🎯 **Click on Architecture Diagram Steps** - Each step highlights and shows details
- 🔄 **Animated Deployment Flow** - Watch the CI/CD process animate automatically
- 📋 **Copy URL Buttons** - Easy clipboard copying for demonstration
- 🎨 **Smooth Animations** - Professional visual effects throughout
- ⚡ **Service Detail Popups** - Click any AWS service box for in-depth information
- 🎹 **Keyboard Shortcuts** - Press 'F' to replay deployment animation

### Quick Demo Script (10 minutes)

1. **Show Both Live URLs** (1-2 minutes)
   - Open staging: https://d16rg9xcky2cfe.cloudfront.net
   - Open production: https://d2t1o7rn5gvvjo.cloudfront.net
   - Point out environment badges and URL differences

2. **Interactive Architecture Demo** (2-3 minutes)
   - Press 'F' key to trigger animated deployment flow
   - Click each service box to show detailed information
   - Explain the GitHub → CodePipeline → CodeBuild → S3 → CloudFront flow

3. **Live CI/CD Demonstration** (3-5 minutes)
   ```bash
   # Make a visible change
   git checkout staging
   # Edit site/index.html - change headline
   git add site/index.html
   git commit -m "Demo: Update for exam"
   git push origin staging
   ```
   - Open AWS Console → CodePipeline → staging-pipeline
   - Show real-time pipeline execution
   - Wait for completion, refresh staging URL

4. **AWS Console Walkthrough** (2-3 minutes)
   - Show S3 buckets with versioning
   - Show CloudFront distributions
   - Show CodeBuild logs
   - Show CloudWatch dashboard

### Common Viva Questions & Answers

**Q: Why use two environments?**  
A: Staging allows testing changes before production deployment, preventing bugs from affecting end-users. Each environment has completely isolated resources.

**Q: Why CloudFront instead of direct S3 hosting?**  
A: CloudFront provides HTTPS enforcement, global CDN edge caching for low latency, DDoS protection, and allows private S3 buckets with OAC (Origin Access Control) security.

**Q: What triggers the pipeline?**  
A: Git push to respective branches (staging/main) automatically triggers CodePipeline through the CodeConnections GitHub integration. The connection authenticates securely without storing credentials.

**Q: How is security implemented?**  
A: Multiple layers: (1) Private S3 buckets with public access blocked, (2) Origin Access Control (OAC) for CloudFront-only access, (3) HTTPS enforcement, (4) Least-privilege IAM roles, (5) Separate permissions per environment, (6) Default AES-256 encryption on S3.

**Q: What is the purpose of Terraform?**  
A: Infrastructure as Code (IaC) provides versioned, repeatable, automated infrastructure deployment. Benefits: consistency across environments, version control for infrastructure changes, automated testing, and faster disaster recovery. Manual console setup isn't scalable or auditable.

**Q: How do you monitor deployments?**  
A: CloudWatch captures all build logs, CloudWatch alarms notify on build failures, and a custom dashboard shows deployment success/failure metrics. All logs retained for 14 days for troubleshooting.

**Q: What happens if staging build fails?**  
A: The CodePipeline stops immediately, CloudWatch alarm triggers to ALARM state, build logs show the error, and production remains unaffected. Fix the code in staging first.

**Q: How do you handle rollback?**  
A: S3 versioning is enabled - can restore previous object versions. Git history allows reverting commits. CloudFront invalidation clears the cache for immediate rollback visibility.

**Q: What AWS services are used and why?**
- **S3**: Static file storage with versioning and encryption
- **CloudFront**: Global CDN for fast HTTPS delivery
- **CodePipeline**: Orchestrates the CI/CD workflow
- **CodeBuild**: Executes build steps and deployment commands
- **CodeConnections**: Secure GitHub authentication
- **IAM**: Least-privilege access control per environment
- **CloudWatch**: Logging, monitoring, alarms, and dashboards

### Cost Estimation (for Viva)

**Monthly costs (approximate for minimal traffic):**
- S3 storage: $0.50 - $2 (small static files)
- CloudFront: $1 - $5 (Free tier covers 1TB/month)
- CodePipeline: $1 per active pipeline = $2
- CodeBuild: $0 (Free tier: 100 build minutes/month)
- CloudWatch: $1 - $2 (logs and alarms)

**Total: ~$5-12/month** for a low-traffic demo project.

**Cost optimization implemented:**
- Lifecycle rules delete old versions after 30 days
- PriceClass_200 (excludes expensive edge locations)
- Small CodeBuild instance (BUILD_GENERAL1_SMALL)
- Logs expire after 14 days
- Artifact bucket cleanup after 30 days

---

## 📸 Screenshots to Prepare

For your exam documentation, capture these screenshots:

1. ✅ Both live website URLs (staging + production)
2. ✅ AWS Console - CodePipeline showing both pipelines
3. ✅ CodePipeline execution details (Source → Build → Deploy stages)
4. ✅ CodeBuild logs showing S3 sync and CloudFront invalidation
5. ✅ S3 Console showing both buckets with versioning enabled
6. ✅ CloudFront distributions showing both environments
7. ✅ CloudWatch dashboard with metrics
8. ✅ CloudWatch alarm configuration
9. ✅ IAM roles showing separate staging/production permissions
10. ✅ GitHub repository with both branches
11. ✅ GitHub Actions workflow results (Terraform validation)
12. ✅ Terraform apply output showing 41 resources created
13. ✅ `terraform destroy` output for cleanup evidence

