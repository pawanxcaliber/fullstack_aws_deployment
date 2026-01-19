# Get the latest Ubuntu 24.04 AMI for Hyderabad
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

# Define the SSH Key (Matches the one on your laptop)
resource "aws_key_pair" "deployer" {
  key_name   = "pawan-ssh-key"
  public_key = file("~/.ssh/id_rsa.pub") 
}

# The App Server Instance
resource "aws_instance" "app_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  key_name               = aws_key_pair.deployer.key_name

  tags = {
    Name = "Pawan-FullStack-Server"
  }

  # Startup Script: Installs software automatically
  user_data = <<-EOF
              #!/bin/bash
              apt-get update -y
              
              # 1. Install Node.js 20
              curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
              apt-get install -y nodejs

              # 2. Install Docker & Compose
              apt-get install -y docker.io docker-compose-plugin
              usermod -aG docker ubuntu

              # 3. Install Nginx (Web Server)
              apt-get install -y nginx
              systemctl start nginx
              systemctl enable nginx

              # 4. Create App Directory & Fix Permissions (For GitLab deployment)
              mkdir -p /var/www/fullstack
              chown -R ubuntu:ubuntu /var/www/fullstack
              chmod -R 755 /var/www/fullstack
              EOF
}
