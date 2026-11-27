# Student Management System (AWS & Docker DevOps Project)

A full-stack, containerized **Student Management System (ERP)** built by **Shantanu Gawai** and deployed on AWS using Infrastructure as Code (CloudFormation), custom VPC networking, Docker, Bash automation, and Amazon S3 backups.

## About The Project & Features

This application manages student records, academic progress, attendance, fees, and assessments through a dual-role web interface backed by a Python Flask REST API (`/api/students`) and JSON data persistence.

### 1. Security & Dual-Role Authentication
- **Admin MFA Login:** Username/password authentication paired with 4-digit mobile OTP verification.
- **Student OTP Login:** Roll ID + registered mobile number verification with verification animation.

### 2. Admin Management Dashboard
- **Student CRUD Operations:** Add, view, search, filter (by course track or `<75%` low attendance), update, and delete student records.
- **Education & Personal Records:** Track qualification, college/university, passing year, marks/CGPA, batch timing, and city.
- **Attendance & Leave Management:** Bulk date-wise roll call, individual `+1 Class` quick-mark, low-attendance (`<75%`) reason tracking, and student leave alert acknowledgements.
- **Fee & EMI Tracking:** Manage Full Payment, EMI Installments, and Pending dues with instant printable Fee Receipts and CSV/JSON exports.
- **Tests & Re-Evaluation Portal:** Schedule timed online MCQ tests or upload checked answer copies, and review student re-evaluation requests with updated marks.

### 3. Student Self-Service Portal
- **Interactive Profile Card:** Front/back flippable student ID card with passport photo upload and barcode.
- **Attendance Calendar:** Monthly date-wise Present/Absent view with leave reason submission to Admin.
- **Online MCQ Tests & Answer Copy Viewer:** Built-in 10-minute timed MCQ quizzes with instant scoring, plus handwritten/PDF answer sheet viewer with question-wise re-check requests.

---

## Technology Stack
- **Frontend:** HTML5, CSS3, Vanilla JavaScript
- **Backend:** Python 3.11, Flask (`app/app.py`), JSON file persistence (`app/data/students.json`)
- **Containerization:** Docker (`docker/Dockerfile`)
- **Automation:** Bash (`scripts/deploy.sh`, `scripts/backup.sh`)
- **Cloud Infrastructure (IaC):** AWS CloudFormation (`cloudformation/infrastructure.yaml`) — Custom VPC, Public Subnet, Internet Gateway, Route Table, Security Group, EC2, IAM Instance Profile, and S3 Bucket with 30-day lifecycle policy

---

## Repository Structure
- `app/app.py` — Flask web server & REST API endpoints
- `app/requirements.txt` — Python dependencies (Flask)
- `app/data/` — Persistent JSON student database
- `app/templates/index.html` — Admin & Student ERP frontend
- `docker/Dockerfile` — Container image definition (exposes port 5000)
- `scripts/deploy.sh` — Automated git pull, Docker build & container restart
- `scripts/backup.sh` — Timestamped `.tar.gz` archive upload to Amazon S3
- `cloudformation/infrastructure.yaml` — Complete AWS VPC, EC2, IAM & S3 IaC template
- `screenshots/` — Deployment & verification screenshots
- `README.md` — Project documentation & deployment guide

---

## AWS Setup, Deployment & Testing Guide

### Step 1: Provision Infrastructure via AWS CloudFormation
1. Open **AWS CloudFormation** in the AWS Console and click **Create stack**.
2. Upload `cloudformation/infrastructure.yaml`.
3. Provide parameters (`KeyName`, `InstanceType`, `AllowedSSHCIDR`, `StudentIdentifier`).
4. Acknowledge IAM resource creation and create the stack.
5. Note `EC2PublicIP` and `S3BackupBucketName` from the stack **Outputs** tab.

### Step 2: Deploy Containerized Application on EC2
Connect to the EC2 instance over SSH and run:

    git clone https://github.com/shaan027/student-management-system.git
    cd student-management-system
    docker build -t student-management:1.0 -f docker/Dockerfile .
    docker run -d --name student-app -p 80:5000 --restart unless-stopped -v $(pwd)/app/data:/app/data student-management:1.0

Open `http://<EC2PublicIP>` in a browser to access the application.

### Step 3: Automated Redeployment & S3 Backup

    chmod +x scripts/*.sh
    ./scripts/deploy.sh
    ./scripts/backup.sh <S3BackupBucketName>

    ### Step 4: Testing & Verification
1. **Verify Container Status & Endpoint:**
   ```bash
   docker ps
   curl -I http://localhost
