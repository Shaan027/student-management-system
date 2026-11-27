# Student Management System — AWS DevOps Project

Containerized Student Management System web application deployed on AWS using custom VPC networking, EC2, Docker, Bash automation, IAM Instance Profile, S3 backups, and AWS CloudFormation.

## Architecture & Request Flow
1. Source code, Dockerfile, Bash scripts, and CloudFormation YAML are stored in GitHub.
2. CloudFormation provisions a custom VPC (10.0.0.0/16), Public Subnet (10.0.1.0/24), Internet Gateway, Route Table, Security Group (Port 80 HTTP & restricted Port 22 SSH), EC2 instance with IAM Role, and S3 bucket (with 30-day lifecycle expiration).
3. Docker packages the Flask application (app/app.py + app/templates/index.html) and runs on port 80:5000 with --restart unless-stopped.
4. scripts/deploy.sh automates git pull, image rebuild, and zero-downtime container replacement.
5. scripts/backup.sh creates a timestamped .tar.gz archive of app/data and uploads it to S3 using the EC2 IAM Role.

## Repository Structure
- app/app.py & app/requirements.txt
- app/templates/index.html
- docker/Dockerfile
- scripts/deploy.sh & scripts/backup.sh
- cloudformation/infrastructure.yaml
- screenshots/
- README.md

## Quick Commands (On EC2)
docker build -t student-management:1.0 -f docker/Dockerfile .
docker run -d --name student-app -p 80:5000 --restart unless-stopped -v $(pwd)/app/data:/app/data student-management:1.0
./scripts/deploy.sh
./scripts/backup.sh <S3BackupBucketName>
