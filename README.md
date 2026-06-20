# AWS Cloud Security Hardening & Continuous Compliance (SOC 2 / ISO 27001)

## 📌 Project Overview
This project demonstrates how to enforce security best practices and compliance frameworks (**SOC 2 Type II** and **ISO/IEC 27001**) on AWS using Infrastructure as Code (Terraform). It automates audit trails, locks down public access, and ensures all resource configuration changes are continuously tracked.

## 🛠️ Architecture & Implemented Security Controls

* **Multi-Region Audit Logging (SOC 2 Compliance):** Configured **AWS CloudTrail** across all regions to record all API activities, ensuring absolute visibility and non-repudiation.
* **Immutable & Encrypted Log Storage (ISO 27001):** Deployed a centralized Amazon S3 Bucket to store audit logs with **AES-256 server-side encryption** enforced.
* **Storage Hardening:** Activated strict `aws_s3_bucket_public_access_block` to prevent data exposure, and enabled log file validation to detect tampering.
* **Continuous Compliance Auditing:** Prepared for **AWS Security Hub** integration with **CIS AWS Foundations Benchmarks v1.4.0** to continuously score the infrastructure's compliance.

## 🚀 How to Deploy

1. Clone the repository:
```bash
   git clone [https://github.com/YOUR_GITHUB_USERNAME/aws-cloud-security-compliance.git](https://github.com/mostafaismail23398/aws-cloud-security-compliance.git)
   cd aws-cloud-security-compliance
 1.  Initialize and apply the Terraform configuration:

Bash


   terraform init

2.    Deploy the security infrastructure:

Bash

terraform apply --auto-approve# aws-cloud-security-compliance
