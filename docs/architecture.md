# UC11 Architecture and Design Notes

## Design decisions

1. **Two isolated environments:** `staging` and `main` branches trigger independent pipelines.
2. **Private S3 origins:** S3 Block Public Access stays enabled. The CloudFront OAC signs origin requests; bucket policies grant read access only to the matching distribution ARN.
3. **Independent deploy permissions:** each CodeBuild service role can write only to its own environment bucket and create invalidations only for its own distribution.
4. **Infrastructure as Code:** Terraform owns resource creation, configuration and deletion.
5. **Operational visibility:** CloudWatch Logs retain build output for 14 days. Failed-build alarms and a dashboard support troubleshooting.
6. **Cost hygiene:** S3 lifecycle policies expire noncurrent object versions and incomplete multipart uploads; the artifact bucket expires old current versions.

## Request path

A visitor requests the CloudFront hostname over HTTPS. CloudFront serves cached content when available. On a cache miss, CloudFront signs a request to the private regional S3 REST endpoint using OAC/SigV4. S3 checks the bucket policy's CloudFront service principal and distribution `AWS:SourceArn` condition before returning the object.

## Deployment path

A commit to GitHub branch `staging` starts the staging CodePipeline. Its CodeBuild project reads `buildspec.yml`, checks deployment variables, labels the page as STAGING, syncs the `site/` directory to the staging bucket, and invalidates the staging distribution. The `main` pipeline performs the same operations using production-only environment values and permissions.

## Threats and controls

| Risk | Control |
|---|---|
| Public exposure of website storage | S3 Block Public Access; private bucket; OAC-only bucket policy |
| HTTP access to site | CloudFront redirects HTTP to HTTPS |
| Deployment to wrong environment | Separate branches, pipelines, CodeBuild projects, roles, buckets and distributions |
| Long-lived object changes / accidental overwrite | S3 versioning; 30-day noncurrent version retention |
| AWS credential leak | Use AWS profile/role authentication; `.gitignore` excludes local tfvars/state; never store access keys in GitHub |
| Over-permissive deployment role | Separate least-privilege S3 and CloudFront permissions per environment |
| Undetected failed deployment | CloudWatch logs, dashboard and failed-build alarms |

## Boundaries and future improvements

This lab is for a static demonstration site and does not include a custom domain, ACM certificate, WAF, centralized notification topic or a formal production approval gate. Those are possible extensions. For a real production service, add review/approval before the `main` release, notifications to an SNS topic, CloudFront access logging, an origin-response/error strategy, and policy enforcement that blocks a release on critical IaC findings.
