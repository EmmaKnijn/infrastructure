output "kairos_iso_id" {
  description = "Vultr Private ISO ID for Kairos Alpine"
  value       = vultr_iso_private.kairos.id
}

output "vpc_id" {
  description = "Vultr VPC ID in ffm1"
  value       = vultr_vpc.ffm1.id
}

output "prx_public_ip" {
  description = "Public IPv4 of ffm1-prod-prx-0001 (point knijn.one and knijn.space DNS here)"
  value       = vultr_instance.ffm1_prod_prx_0001.main_ip
}

output "prx_public_ipv6" {
  description = "Public IPv6 of ffm1-prod-prx-0001"
  value       = vultr_instance.ffm1_prod_prx_0001.v6_main_ip
}

output "prx_vpc_ip" {
  description = "Private Vultr VPC IP of ffm1-prod-prx-0001"
  value       = vultr_instance.ffm1_prod_prx_0001.internal_ip
}

output "dkr_public_ip" {
  description = "Public IPv4 of ffm1-prod-dkr-0001 (firewalled off; traffic enters via ffm1-prod-prx-0001)"
  value       = vultr_instance.ffm1_prod_dkr_0001.main_ip
}

output "dkr_vpc_ip" {
  description = "Private Vultr VPC IP of ffm1-prod-dkr-0001 (use this as Caddy upstream)"
  value       = vultr_instance.ffm1_prod_dkr_0001.internal_ip
}

output "block_storage_id" {
  description = "Vultr Block Storage ID attached to ffm1-prod-dkr-0001 (populated after cutover)"
  value       = length(vultr_block_storage.dkr_data) > 0 ? vultr_block_storage.dkr_data[0].id : null
}
