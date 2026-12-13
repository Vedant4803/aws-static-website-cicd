# Suggested 12-Hour Execution Plan

| Time | Activity | Completion evidence |
|---:|---|---|
| 1 hour | Understand architecture, create AWS/GitHub access and install Terraform/AWS CLI | Architecture reviewed; `aws sts get-caller-identity` succeeds |
| 1 hour | Create repository, website and `main`/`staging` branches | GitHub repository has website and Terraform files; both branches exist |
| 2.5 hours | Review and provision S3, encryption, versioning, lifecycle, CloudFront and OAC with Terraform | `terraform plan/apply` succeeds; private buckets and distributions exist |
| 1.5 hours | Review IAM roles/policies and authorize GitHub CodeConnections | Connection status is Available; no credentials are stored in Git |
| 2 hours | Configure/inspect CodeBuild and CodePipeline resources provisioned by Terraform | Both pipelines exist and can retrieve their branch source |
| 1 hour | Run branch-based staging and production deployment tests | Both CloudFront URLs show the correct environment and changes |
| 1 hour | Review CloudWatch logs, alarms, dashboard and GitHub IaC checks | Monitoring and security evidence captured |
| 2 hours | Prepare README/demo/viva, capture screenshots and perform cleanup | Documentation complete; `terraform destroy` evidence saved |

Total: **12 hours**. Actual time depends on AWS account permissions, GitHub App approval and CloudFront distribution deployment time.
