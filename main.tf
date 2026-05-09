terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "azuread" {}

# =============================================
# Resource Group
# =============================================
resource "azurerm_resource_group" "identity" {
  name     = "rg-identity-lab"
  location = var.location

  tags = {
    Environment = "Lab"
    Project     = "Azure-Identity"
  }
}

# =============================================
# Secure Random Password
# =============================================
resource "random_password" "default" {
  length           = 16
  special          = true
  override_special = "!@#$%^&*"
}

# =============================================
# Users from CSV
# =============================================
locals {
  users = csvdecode(file("${path.module}/users.csv"))
}

resource "azuread_user" "users" {
  for_each = { for user in local.users : user.upn => user }

  user_principal_name = each.value.upn
  display_name        = "${each.value.first_name} ${each.value.last_name}"
  given_name          = each.value.first_name
  surname             = each.value.last_name
  department          = each.value.department
  job_title           = each.value.department

  password              = random_password.default.result
  force_password_change = true
}

# =============================================
# Security Group
# =============================================
resource "azuread_group" "dev_users" {
  display_name     = "Terraform-Dev-Users"
  security_enabled = true
  description      = "Development team group managed by Terraform"
}

# =============================================
# Add users to group
# =============================================
resource "azuread_group_member" "dev_members" {
  for_each = azuread_user.users

  group_object_id  = azuread_group.dev_users.id
  member_object_id = each.value.id
}

# =============================================
# Outputs
# =============================================
output "created_users" {
  description = "List of created Azure AD users"
  value       = { for u in azuread_user.users : u.user_principal_name => u.display_name }
}

output "dev_group_name" {
  value = azuread_group.dev_users.display_name
}

output "dev_group_object_id" {
  value = azuread_group.dev_users.id
}

output "initial_password" {
  description = "Initial password for all users (change immediately after first login)"
  value       = random_password.default.result
  sensitive   = true
}