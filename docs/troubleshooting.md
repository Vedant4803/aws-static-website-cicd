# Troubleshooting

| Symptom | Likely cause | What to check |
|---|---|---|
| Terraform cannot create CodeConnections / pipeline source action | Unsupported region or missing permissions | Verify region is `ap-south-1`; ensure the Terraform identity can create/pass the connection. |
| Connection stays PENDING | GitHub App authorization not completed | Developer Tools → Settings → Connections; update the pending connection and authorize the right repository. |
| Pipeline source action fails | Connection not Available, wrong repository capitalization or missing branch | Check connection status, `github_full_repository`, and that the branch exists. |
| Pipeline does not start after a push | Connection permission or source trigger not ready | Confirm connection is Available; push a new commit or use Release change to test. |
| CodeBuild says `AccessDenied` for S3 | Build role policy or target variables incorrect | Check BUCKET_NAME and staging/production role permissions. Do not attach broad admin permissions as a workaround. |
| CodeBuild says `AccessDenied` for invalidation | Missing/incorrect CloudFront distribution permission | Confirm DISTRIBUTION_ID matches the environment and IAM role permits `cloudfront:CreateInvalidation` on that distribution ARN. |
| CloudFront returns 403 | Distribution still deploying or bucket policy/OAC mismatch | Wait for status Deployed; check OAC signing behavior and the matching `AWS:SourceArn` bucket policy. |
| CloudFront shows old content | Cached object | Inspect CodeBuild log for successful invalidation; wait briefly and refresh the CloudFront URL. |
| `terraform destroy` fails for CloudFront | Distribution must be disabled before deletion | Set both distributions `enabled = false`, apply, wait until deployed disabled, then destroy. |
| Terraform says bucket not empty | Objects/versions remain | The provided buckets use `force_destroy`; check permissions and retry destroy. Never manually delete state to solve this. |

For any failed deployment, start with the failed CodePipeline action, then open the corresponding CodeBuild build logs in CloudWatch.
