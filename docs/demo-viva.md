# UC11 — Demonstration Checklist and Viva Preparation

## Suggested 8–10 minute demonstration

1. **Architecture (1 minute):** explain the GitHub → CodePipeline → CodeBuild → private S3 → CloudFront flow, and the separate staging/production paths.
2. **IaC (1 minute):** show `terraform/` and explain `terraform init`, `validate`, `plan` and `apply`.
3. **AWS services (1 minute):** show both S3 buckets, both CloudFront distributions, OAC and the two pipelines.
4. **Staging deployment (2 minutes):** change text on branch `staging`, commit and push, then show the staging pipeline and CodeBuild logs, then refresh the staging URL.
5. **Production deployment (2 minutes):** merge the tested change to `main`, show the separate production pipeline, then refresh the production URL.
6. **Security and operations (1 minute):** show S3 Block Public Access, OAC bucket policy, IAM role boundaries, CloudWatch dashboard and alarms.
7. **Cost and cleanup (1 minute):** show lifecycle rules and explain the final `terraform destroy` evidence.

## Evidence to capture

- Architecture diagram and Git branches.
- Terraform plan showing resources to be created.
- CodeConnections status `Available`.
- Successful staging and production CodePipeline execution pages.
- CodeBuild logs showing S3 sync and CloudFront invalidation.
- Two CloudFront pages displaying different environment labels.
- S3 Block Public Access and CloudFront OAC configuration.
- CloudWatch dashboard and alarm list.
- GitHub Actions Terraform validation and Checkov scan results.
- `terraform destroy` completion and screenshots showing resources removed.

## Viva questions and concise answers

**1. What is CI/CD?**  
Continuous Integration automatically validates and integrates code changes. Continuous Delivery/Deployment automates preparing or releasing those changes to an environment.

**2. Why use S3 for a static website?**  
S3 provides durable object storage for static files such as HTML, CSS, JavaScript and images.

**3. Why put CloudFront in front of S3?**  
CloudFront caches content at edge locations, supports HTTPS and reduces repeated origin requests.

**4. What is Origin Access Control?**  
OAC lets CloudFront sign requests to an S3 origin. The bucket policy can then allow only the intended CloudFront distribution to read the objects.

**5. Why are the S3 website buckets private?**  
Users access the site through CloudFront, so direct public bucket access is unnecessary. Keeping the buckets private reduces exposure.

**6. Why are there two pipelines?**  
Separate pipelines make the branch-to-environment mapping explicit and prevent a staging change from automatically deploying to production.

**7. What does CodePipeline do compared with CodeBuild?**  
CodePipeline orchestrates the workflow stages. CodeBuild executes the commands in `buildspec.yml`.

**8. What does `aws s3 sync --delete` do?**  
It copies changed/new files to the target bucket and removes destination objects that no longer exist in the source directory. S3 versioning preserves older versions for the configured retention period.

**9. Why invalidate CloudFront after deployment?**  
CloudFront may still have cached old objects. An invalidation asks CloudFront to refresh the specified paths on subsequent requests.

**10. What is Terraform state?**  
Terraform state maps the configuration to real infrastructure and records resource identifiers and attributes. It must be protected and must not be committed to Git.

**11. What does least privilege mean here?**  
A staging build role writes only to the staging bucket and invalidates only the staging distribution. Production has a separate role with production-only access.

**12. How is this project monitored?**  
CodeBuild sends build output to CloudWatch Logs. CodeBuild failure/success metrics appear on the dashboard, and a failed build can put the matching alarm into ALARM state.

**13. What is the purpose of S3 versioning?**  
It preserves prior object versions so an overwritten or deleted object can be recovered while noncurrent versions remain within the lifecycle retention window.

**14. How do you reduce cost?**  
Use small CodeBuild compute, a suitable CloudFront price class, short log retention, S3 lifecycle rules and delete all lab resources after evaluation.

**15. Why use Terraform instead of only the AWS Console?**  
Terraform makes the infrastructure repeatable, reviewable, version-controlled and removable through code. It directly addresses the IaC and automation requirement in the rubric.

## Final checklist

- [ ] Both branches exist (`staging`, `main`).
- [ ] GitHub connection status is Available.
- [ ] Staging pipeline deploys only to staging resources.
- [ ] Production pipeline deploys only to production resources.
- [ ] Both CloudFront URLs load correctly over HTTPS.
- [ ] No AWS keys or secrets are committed to GitHub.
- [ ] Terraform and GitHub Actions checks have been demonstrated.
- [ ] CloudWatch logs, dashboard and alarms have been shown.
- [ ] AWS resources have been destroyed and cleanup evidence saved.
