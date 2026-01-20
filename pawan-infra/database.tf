# Variable for DB Password (You will enter this in the terminal)
variable "db_password" {
  description = "The password for the database"
  type        = string
  sensitive   = true
}

# The Subnet Group (Combines the two private subnets)
resource "aws_db_subnet_group" "db_subnet" {
  name       = "main-subnet-group"
  subnet_ids = [aws_subnet.private.id, aws_subnet.private_b.id]

  tags = {
    Name = "My DB Subnet Group"
  }
}

# The Database Instance
resource "aws_db_instance" "postgres" {
  allocated_storage      = 20
  db_name                = "pawandb"
  engine                 = "postgres"
  engine_version         = "16.11"
  instance_class         = "db.t3.micro"
  username               = "pawanadmin"
  password               = var.db_password
  parameter_group_name   = "default.postgres16"
  skip_final_snapshot    = true
  publicly_accessible    = false
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.db_subnet.name
}
