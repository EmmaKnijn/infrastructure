variable "vultr_api_key" {
  description = "Vultr API key"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "Vultr region code (fra = Frankfurt / ffm1)"
  type        = string
  default     = "fra"
}

variable "prx_plan" {
  description = "Vultr plan ID for ffm1-prod-prx-0001 (1GB edge proxy + Komodo Core)"
  type        = string
  default     = "vc2-1c-1gb"
}

variable "dkr_plan" {
  description = "Vultr plan ID for ffm1-prod-dkr-0001 (4GB Docker workload node)"
  type        = string
  default     = "vc2-2c-4gb"
}

variable "attach_block_storage" {
  description = "Set to true during cutover (after importing your existing block storage) to attach it to ffm1-prod-dkr-0001."
  type        = bool
  default     = false
}

variable "block_storage_size_gb" {
  description = "Size in GB of the existing Vultr Block Storage to reattach to ffm1-prod-dkr-0001"
  type        = number
  default     = 50
}

variable "block_storage_label" {
  description = "Label of the existing Vultr Block Storage"
  type        = string
  default     = "workload-data"
}

variable "block_storage_device" {
  description = "Linux block device path for the Vultr Block Storage inside ffm1-prod-dkr-0001 (e.g. /dev/vdb or /dev/vdb1)"
  type        = string
  default     = "/dev/vdb1"
}

variable "kairos_iso_url" {
  description = "Public URL of the Kairos Alpine ISO published by GitHub Actions"
  type        = string
  default     = "https://github.com/emmaknijn/infrastructure/releases/download/latest/kairos-knijn.iso"
}

variable "ssh_public_key" {
  description = "SSH public key for the 'emma' user on Kairos nodes"
  type        = string
}

variable "netbird_setup_key" {
  description = "Reusable NetBird setup key for joining ffm1-prod-prx-0001 and ffm1-prod-dkr-0001"
  type        = string
  sensitive   = true
}

variable "allow_public_ssh" {
  description = "Temporarily open TCP/22 on public firewalls during initial Kairos ISO setup. Set to false once NetBird is connected."
  type        = bool
  default     = false
}

variable "vpc_subnet" {
  description = "Private subnet CIDR for the Vultr VPC in ffm1"
  type        = string
  default     = "10.10.0.0"
}

variable "vpc_subnet_mask" {
  description = "Subnet mask length for the Vultr VPC"
  type        = number
  default     = 24
}
