terraform {
  required_version = ">= 1.6.0"

  required_providers {
    vultr = {
      source  = "vultr/vultr"
      version = "~> 2.23"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }

  # Default: local state (gitignored).
  # Uncomment below if you prefer Cloudflare R2 (S3-compatible) or Terraform Cloud later.
  # backend "s3" {
  #   bucket                      = "knijn-terraform-state"
  #   key                         = "infrastructure/terraform.tfstate"
  #   region                      = "auto"
  #   skip_credentials_validation = true
  #   skip_metadata_api_check     = true
  #   skip_region_validation      = true
  #   skip_requesting_account_id  = true
  #   use_path_style              = true
  # }
}

provider "vultr" {
  api_key = var.vultr_api_key
}
