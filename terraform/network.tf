# Private Vultr VPC in Frankfurt (ffm1) for free, low-latency traffic between
# ffm1-prod-prx-0001 (Caddy) and ffm1-prod-dkr-0001 (Docker workloads).
resource "vultr_vpc" "ffm1" {
  description    = "ffm1-prod-vpc"
  region         = var.region
  v4_subnet      = var.vpc_subnet
  v4_subnet_mask = var.vpc_subnet_mask
}

# --- Firewall Group: ffm1-prod-prx-0001 (1GB edge proxy) ---
# Public HTTP (80) and HTTPS (443) for Caddy; everything else denied (access via NetBird).
resource "vultr_firewall_group" "prx" {
  description = "ffm1-prod-prx"
}

resource "vultr_firewall_rule" "prx_http_v4" {
  firewall_group_id = vultr_firewall_group.prx.id
  protocol          = "tcp"
  ip_type           = "v4"
  subnet            = "0.0.0.0"
  subnet_size       = 0
  port              = "80"
  notes             = "Caddy HTTP (ACME HTTP-01 & redirect)"
}

resource "vultr_firewall_rule" "prx_https_v4" {
  firewall_group_id = vultr_firewall_group.prx.id
  protocol          = "tcp"
  ip_type           = "v4"
  subnet            = "0.0.0.0"
  subnet_size       = 0
  port              = "443"
  notes             = "Caddy HTTPS"
}

resource "vultr_firewall_rule" "prx_http_v6" {
  firewall_group_id = vultr_firewall_group.prx.id
  protocol          = "tcp"
  ip_type           = "v6"
  subnet            = "::"
  subnet_size       = 0
  port              = "80"
  notes             = "Caddy HTTP (IPv6)"
}

resource "vultr_firewall_rule" "prx_https_v6" {
  firewall_group_id = vultr_firewall_group.prx.id
  protocol          = "tcp"
  ip_type           = "v6"
  subnet            = "::"
  subnet_size       = 0
  port              = "443"
  notes             = "Caddy HTTPS (IPv6)"
}

resource "vultr_firewall_rule" "prx_ssh_temp" {
  count             = var.allow_public_ssh ? 1 : 0
  firewall_group_id = vultr_firewall_group.prx.id
  protocol          = "tcp"
  ip_type           = "v4"
  subnet            = "0.0.0.0"
  subnet_size       = 0
  port              = "22"
  notes             = "Temporary SSH during initial setup"
}

# --- Firewall Group: ffm1-prod-dkr-0001 (4GB Docker workload node) ---
# Zero public ingress by default! Only reachable via Vultr VPC (from Caddy) and NetBird.
resource "vultr_firewall_group" "dkr" {
  description = "ffm1-prod-dkr"
}

resource "vultr_firewall_rule" "dkr_ssh_temp" {
  count             = var.allow_public_ssh ? 1 : 0
  firewall_group_id = vultr_firewall_group.dkr.id
  protocol          = "tcp"
  ip_type           = "v4"
  subnet            = "0.0.0.0"
  subnet_size       = 0
  port              = "22"
  notes             = "Temporary SSH during initial setup"
}
