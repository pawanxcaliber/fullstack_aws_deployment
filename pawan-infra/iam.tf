resource "aws_iam_user" "gitlab_runner" {
  name = "gitlab-runner-bot"
}

resource "aws_iam_access_key" "gitlab_key" {
  user = aws_iam_user.gitlab_runner.name
}

# Grant S3 Access (Standard for deployment artifacts)
resource "aws_iam_user_policy" "s3_access" {
  name = "GitLabS3FullAccess"
  user = aws_iam_user.gitlab_runner.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["s3:*"]
      Effect   = "Allow"
      Resource = "*"
    }]
  })
}
