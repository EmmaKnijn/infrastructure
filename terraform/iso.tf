# Import the custom Kairos Alpine ISO directly from GitHub Releases into Vultr.
# Once uploaded, attach this ISO to an instance in Vultr to install Kairos in-place,
# then detach the ISO after reboot. Future OS updates use `kairos-agent upgrade`.
resource "vultr_iso_private" "kairos" {
  url = var.kairos_iso_url
}
