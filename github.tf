# Actions variables read by the app repo's .github/workflows/deploy.yml

locals {
  github_actions_variables = {
    AWS_ROLE_ARN               = aws_iam_role.deploy.arn
    AWS_REGION                 = var.aws_region
    S3_BUCKET                  = aws_s3_bucket.site.bucket
    CLOUDFRONT_DISTRIBUTION_ID = aws_cloudfront_distribution.site.id
  }
}

resource "github_actions_variable" "deploy" {
  for_each      = local.github_actions_variables
  repository    = var.github_repo
  variable_name = each.key
  value         = each.value
}
