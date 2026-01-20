# Automated Full Stack Deployment on AWS
**Author:** Pawan  
**Status:** ✅ Deployed & Live

**Tech Stack:** React (Vite) | Node.js (Express) | PostgreSQL (AWS RDS) | Terraform | Docker | GitLab CI/CD

## 📖 Overview
This project demonstrates a complete DevOps Lifecycle. It automatically provisions cloud infrastructure using Terraform and deploys a distributed full-stack application using GitLab CI/CD pipelines.

### Architecture
*   **Infrastructure:** AWS VPC, Public Subnets, Internet Gateway.
*   **Compute:** EC2 Instance (Ubuntu 24.04) hosting Docker containers.
*   **Database:** AWS RDS (PostgreSQL 16) inside a private security group.
*   **Automation:** GitLab CI builds Docker images and pushes them to EC2.

## 📂 Project Structure
```text
.
├── backend                 # Node.js Express API
│   ├── db.js
│   ├── Dockerfile
│   ├── index.js
│   └── package.json
├── database                # SQL Initialization scripts
│   └── init.sql
├── docker-compose.yml      # Local development orchestration
├── frontend                # React Vite Application
│   ├── Dockerfile
│   ├── src
│   └── vite.config.js
└── pawan-infra             # Terraform Infrastructure as Code
    ├── compute.tf          # EC2 Instance & User Data
    ├── database.tf         # RDS PostgreSQL Instance
    ├── iam.tf              # Gitlab User Permissions
    ├── outputs.tf          # IP & Endpoint Outputs
    ├── provider.tf         # AWS Provider (Hyderabad Region)
    ├── security.tf         # Security Groups (Firewalls)
    └── vpc.tf              # Networking (VPC, Subnets, IGW)
```

## 🛠️ Phase 1: Local Setup & Security
Before touching the cloud, we secured our credentials and local environment.

### 1. Generate SSH Keys (The "Keys to the Castle")
Used to securely access the EC2 instance without passwords.
```bash
# Generate a new key pair
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa

# View the Public Key (for Terraform)
cat ~/.ssh/id_rsa.pub

# View the Private Key (for GitLab)
cat ~/.ssh/id_rsa
```

### 2. AWS IAM User Setup
We created a dedicated "Bot User" (`gitlab-runner-bot`) so GitLab can talk to AWS without using Root credentials.
*   **Permissions:** `AmazonEC2FullAccess`, `AmazonRDSFullAccess`.
*   **Credentials:** Access Key ID (`AKIA...`) & Secret Access Key.

## 🏗️ Phase 2: Infrastructure as Code (Terraform)
We replaced manual clicking in the AWS Console with code.

### 1. The Infrastructure (`pawan-infra/`)
*   **vpc.tf:** Created a custom Network (VPC) + Internet Gateway.
*   **compute.tf:** Provisioned the EC2 Server.
*   **database.tf:** Provisioned the RDS PostgreSQL Database.
*   **security.tf:** Configured Firewalls (Security Groups).
    *   *App SG:* Allowed Ports 22 (SSH), 80 (Frontend), 5000 (Backend API).
    *   *DB SG:* Allowed Port 5432 only from the App Server.

#### 📦 Provisioned Resources (Terraform State)
These are the actual AWS resources created by our code:
```text
data.aws_ami.ubuntu
aws_db_instance.postgres
aws_db_subnet_group.db_subnet
aws_iam_access_key.gitlab_key
aws_iam_user.gitlab_runner
aws_iam_user_policy.s3_access
aws_instance.app_server
aws_internet_gateway.gw
aws_key_pair.deployer
aws_route_table.public_rt
aws_route_table_association.public_assoc
aws_security_group.app_sg
aws_security_group.db_sg
aws_subnet.private
aws_subnet.private_b
aws_subnet.public
aws_vpc.main
```

### 2. Terraform Commands
```bash
cd pawan-infra

# Initialize Terraform plugins
terraform init

# Preview changes
terraform plan

# Build the Infrastructure
terraform apply
```

### 3. Retrieve Secrets
Terraform hid the sensitive keys. We revealed them with:
```bash
# Get the IP Address
terraform output public_ip

# Get the Database URL
terraform output db_endpoint

# Get the Secret Key for GitLab
terraform output -raw gitlab_secret_key
```

## 🔄 Phase 3: The CI/CD Pipeline
We automated deployment so we never have to copy files manually.

### 1. GitLab Variables (The Bridge)
Configured in **Settings > CI/CD > Variables**:

| Key | Purpose |
| :--- | :--- |
| `SSH_PRIVATE_KEY` | Allows GitLab to SSH into EC2 (Copy the WHOLE block!). |
| `SERVER_IP` | The EC2 Public IP from Terraform. |
| `DB_HOST` | The RDS Endpoint (without `:5432`). |
| `DB_PASSWORD` | The secure database password. |
| `AWS_ACCESS_KEY_ID` | For future AWS CLI commands. |
| `AWS_SECRET_ACCESS_KEY` | For future AWS CLI commands. |

### 2. The Pipeline (`.gitlab-ci.yml`)
The pipeline performs these steps automatically on every git push:
1.  **Connect:** SSH into the EC2 server.
2.  **Transfer:** SCP the project files.
3.  **Build:** Run `docker build` for Frontend and Backend separately.
4.  **Deploy:**
    *   **Backend:** Runs on Port 5000 (Linked to RDS).
    *   **Frontend:** Runs on Port 80 (Mapped to container port 5173).

## 🔧 Phase 4: Troubleshooting (The "Battle Scars")
This project wasn't easy. Here are the critical issues we faced and fixed.

### ❌ Issue 1: "Permission Denied (publickey)" / Libcrypto Error
*   **Cause:** The SSH Private Key in GitLab was missing the headers or had formatting errors.
*   **Fix:** Copied the entire key from `-----BEGIN...` to `-----END...` directly from `cat ~/.ssh/id_rsa`.

### ❌ Issue 2: "Address already in use: 80"
*   **Cause:** The server came with Nginx pre-installed, blocking our Docker container.
*   **Fix:**
    ```bash
    sudo systemctl stop nginx
    sudo systemctl disable nginx
    ```

### ❌ Issue 3: 500 Internal Server Error (Missing Tables)
*   **Cause:** The RDS database was created, but it was empty. The backend crashed trying to write to a "users" table.
*   **Fix:** Manually ran the initialization script from the server:
    ```bash
    sudo apt install postgresql-client -y
    psql -h $DB_HOST -U pawanadmin -d pawandb -f ~/cloud-project/database/init.sql
    ```

### ❌ Issue 4: The "Localhost Trap"
*   **Cause:** Frontend was trying to fetch `localhost:5000`. This failed because the API is on AWS, not the user's laptop.
*   **Fix:** Updated Frontend API URL to `http://<YOUR_EC2_IP>:5000`.

## ✅ Phase 5: Verification & Success
How to prove the system works.

1.  **Access the App**
    *   Visit: `http://<YOUR_EC2_IP>`
    *   Frontend loads successfully.
    *   Users fetched from RDS Database.

2.  **Check Backend Logs**
    SSH into the server and run:
    ```bash
    sudo docker logs my-backend
    # Output: "Server running on port 5000"
    ```

3.  **Check Database**
    Connect to the DB and verify data persistence:
    ```bash
    psql -h <RDS_ENDPOINT> -U pawanadmin -d pawandb
    # Run SQL:
    SELECT * FROM users;
    ```

## 🚀 Final Commands Summary
Use these for quick maintenance.

**Deploy Code:**
```bash
git add .
git commit -m "Update feature"
git push origin main
```

**SSH into Server:**
```bash
ssh -i ~/.ssh/id_rsa ubuntu@<YOUR_EC2_IP>
```

**Restart Containers Manually (If needed):**
```bash
sudo docker restart my-backend
sudo docker restart my-frontend
```

**Destroy Infrastructure (To save money):**
```bash
cd pawan-infra
terraform destroy
```
