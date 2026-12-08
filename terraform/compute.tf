# --- ffm1-prod-prx-0001 (1GB Edge Proxy + Komodo Core) ---
resource "vultr_instance" "ffm1_prod_prx_0001" {
  label             = "ffm1-prod-prx-0001"
  hostname          = "ffm1-prod-prx-0001"
  region            = var.region
  plan              = var.prx_plan
  iso_id            = vultr_iso_private.kairos.id
  enable_ipv6       = true
  firewall_group_id = vultr_firewall_group.prx.id
  vpc_ids           = [vultr_vpc.ffm1.id]

  lifecycle {
    # Prevent Terraform from recreating the VPS after you detach the Kairos ISO
    ignore_changes = [
      os_id,
      iso_id,
      user_data,
      ssh_key_ids,
    ]
  }
}

# --- ffm1-prod-dkr-0001 (4GB Docker Workload Node) ---
resource "vultr_instance" "ffm1_prod_dkr_0001" {
  label             = "ffm1-prod-dkr-0001"
  hostname          = "ffm1-prod-dkr-0001"
  region            = var.region
  plan              = var.dkr_plan
  iso_id            = vultr_iso_private.kairos.id
  enable_ipv6       = true
  firewall_group_id = vultr_firewall_group.dkr.id
  vpc_ids           = [vultr_vpc.ffm1.id]

  lifecycle {
    ignore_changes = [
      os_id,
      iso_id,
      user_data,
      ssh_key_ids,
    ]
  }
}

# --- Existing Vultr Block Storage (reattached to ffm1-prod-dkr-0001 during cutover) ---
# Phase 1: attach_block_storage = false (volume is untouched on your old VPS).
# Phase 2: Import the existing block storage, set attach_block_storage = true, and apply.
# PROTECTED: prevent_destroy ensures Terraform will never delete your data volume.
resource "vultr_block_storage" "dkr_data" {
  count                = var.attach_block_storage ? 1 : 0
  label                = var.block_storage_label
  region               = var.region
  size_gb              = var.block_storage_size_gb
  attached_to_instance = vultr_instance.ffm1_prod_dkr_0001.id
  live                 = true

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [block_type]
  }
}

# --- Render Kairos Cloud-Config files locally (gitignored) ---
# Use these rendered files when running `kairos-agent manual-install` from the Kairos ISO.
resource "local_sensitive_file" "prx_cloud_config" {
  filename        = "${path.module}/../kairos/cloud-config/ffm1-prod-prx-0001.rendered.yaml"
  file_permission = "0600"
  content = templatefile("${path.module}/../kairos/cloud-config/ffm1-prod-prx-0001.yaml.tftpl", {
    ssh_public_key    = var.ssh_public_key
    netbird_setup_key = var.netbird_setup_key
  })
}

resource "local_sensitive_file" "dkr_cloud_config" {
  filename        = "${path.module}/../kairos/cloud-config/ffm1-prod-dkr-0001.rendered.yaml"
  file_permission = "0600"
  content = templatefile("${path.module}/../kairos/cloud-config/ffm1-prod-dkr-0001.yaml.tftpl", {
    ssh_public_key       = var.ssh_public_key
    netbird_setup_key    = var.netbird_setup_key
    block_storage_device = var.block_storage_device
  })
}
