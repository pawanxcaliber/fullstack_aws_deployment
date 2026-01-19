output "server_public_ip" {
  description = "Connect to your server here"
  value       = aws_instance.app_server.public_ip
}

output "database_endpoint" {
  description = "Put this in your .env file as DB_HOST"
  value       = aws_db_instance.postgres.endpoint
}

output "gitlab_access_key" {
  value = aws_iam_access_key.gitlab_key.id
}

output "gitlab_secret_key" {
  value     = aws_iam_access_key.gitlab_key.secret
  sensitive = true
}
