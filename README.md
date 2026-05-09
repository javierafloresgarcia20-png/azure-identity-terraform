# Azure Identity Terraform - Home Lab

This repository demonstrates **Azure Entra ID (Azure AD)** management using Terraform. It creates users, security groups, and shows proper identity governance practices.

## Architecture
- Azure AD Users (bulk creation from CSV)
- Azure AD Security Group
- Group Membership Management
- Strong random password generation
- Ready for integration with AKS, VMs, and other Azure services

## Technologies Used
- **Terraform** ≥ 1.5
- **AzureAD Provider** ~> 2.0
- **AzureRM Provider**
- Random provider (secure passwords)

## Features
- Bulk user creation from CSV file
- Automatic group membership
- Secure random password generation
- Force password change on first login
- Reusable and scalable design

## How to Deploy

```bash
# 1. Clone the repository
git clone https://github.com/javierafloresgarcia20-png/azure-identity-terraform.git
cd azure-identity-terraform

# 2. Copy example variables
cp terraform.tfvars.example terraform.tfvars

# 3. Initialize Terraform
terraform init

# 4. Review the plan
terraform plan

# 5. Deploy users and groups
terraform apply

## After Deployment
# View created users
terraform output created_users

# View group information
terraform output dev_group_name
terraform output dev_group_object_id
