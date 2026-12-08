# knijn.one & knijn.space Infrastructure

Minimal, immutable, GitOps-driven infrastructure on **Vultr (`ffm1` / Frankfurt)** using **Kairos Alpine Core**, **Terraform**, **Komodo**, **Caddy**, and **NetBird Cloud**.

## Architecture

```
Internet (80/443)
       │
       ▼
┌───────────────────────────────────────────────────┐
│  ffm1-prod-prx-0001 (1GB RAM, ffm1, Kairos Alpine)│
│  • Caddy (HTTP-01 auto-HTTPS proxy)               │
│  • Komodo Core (FerretDB v2 + Postgres)           │
│  • Komodo Periphery                               │
│  • NetBird (private admin access)                 │
└────────────────────────┬──────────────────────────┘
                         │ Vultr VPC (free, private) + NetBird
                         ▼
┌───────────────────────────────────────────────────┐
│  ffm1-prod-dkr-0001 (4GB RAM, ffm1, Kairos Alpine)│
│  • Public firewall CLOSED                         │
│  • Komodo Periphery                               │
│  • App stacks (knijn.one / knijn.space)           │
│  • Existing Vultr Block Storage (/mnt/data)       │
└───────────────────────────────────────────────────┘
                         ▲
                         │ NetBird Cloud (free tier)
                  Laptop / Desktop
              (SSH, Komodo UI, local backups)
```

## Repository Layout

- `kairos/Dockerfile` — Custom **Kairos Alpine Core** OCI image (no Kubernetes, OpenRC, Docker + Compose + NetBird baked in).
- `.github/workflows/build-kairos.yml` — Builds & pushes `ghcr.io/emmaknijn/infrastructure-kairos` and publishes a bootable `.iso` via AuroraBoot to GitHub Releases.
- `kairos/cloud-config/` — Kairos cloud-config templates for `ffm1-prod-prx-0001` and `ffm1-prod-dkr-0001` (`ffm1-prod-dkr-0001` pins `install.device: /dev/vda` so attached block storage is never touched).
- `terraform/` — Vultr VPC, Firewall Groups, Private ISO import, fresh VPS provisioning, and `prevent_destroy`-protected block storage cutover.
- `komodo/resources.toml` — Komodo GitOps Resource Sync definition.
- `stacks/` — Core Docker Compose stacks (`komodo-core`, `periphery`, `caddy`).

---

## Step-by-Step Provisioning & Block Storage Cutover

### 1. Build the Kairos Alpine Image & ISO
Push this repo to `github.com/emmaknijn/infrastructure` (public repo so Vultr can pull the ISO and nodes can pull from GHCR without tokens).
GitHub Actions (`.github/workflows/build-kairos.yml`) will automatically build the OCI image and publish `kairos-knijn.iso` under the `latest` release.

### 2. Phase 1 — Provision Fresh VPSes with Terraform
Leave `attach_block_storage = false` during Phase 1 so your existing block storage stays untouched on your old VPS while you bring up the new nodes.

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Fill in your Vultr API key, SSH public key, and NetBird setup key

terraform init
terraform apply
```

This provisions:
- `ffm1-prod-prx-0001` (1GB) and `ffm1-prod-dkr-0001` (4GB) booted from `kairos-knijn.iso`
- `ffm1-prod-vpc` + firewalls (`ffm1-prod-prx` and `ffm1-prod-dkr`)
- Local gitignored cloud-config files:
  - `kairos/cloud-config/ffm1-prod-prx-0001.rendered.yaml`
  - `kairos/cloud-config/ffm1-prod-dkr-0001.rendered.yaml`

### 3. Install Kairos Alpine on Both New VPSes
For each new VPS (`ffm1-prod-prx-0001` and `ffm1-prod-dkr-0001`):
1. Open the Vultr Console (the VPS is already booted into the Kairos ISO).
2. Transfer or paste its rendered cloud-config (`*.rendered.yaml`) to `/tmp/config.yaml`.
3. Run:
   ```bash
   sudo kairos-agent manual-install /tmp/config.yaml
   ```
4. Once complete, **detach the ISO** in the Vultr dashboard and reboot.
5. Verify both nodes appear online in **NetBird Cloud** (`ffm1-prod-prx-0001` and `ffm1-prod-dkr-0001`).

### 4. Bootstrap Komodo Core & Periphery
1. **On `ffm1-prod-prx-0001`** (via NetBird SSH):
   ```bash
   cd /usr/local/komodo
   # Copy stacks/komodo-core/compose.yaml and compose.env.example -> compose.env
   # Edit compose.env with generated secrets
   docker compose --env-file compose.env up -d
   ```
2. **On `ffm1-prod-dkr-0001`** (via NetBird SSH):
   ```bash
   cd /usr/local/periphery
   # Copy stacks/periphery/compose.yaml and compose.env.example -> compose.env
   # Set PERIPHERY_PASSKEYS to match KOMODO_PASSKEY
   docker compose --env-file compose.env up -d
   ```
3. Open Komodo Core over NetBird at `http://ffm1-prod-prx-0001.netbird.cloud:9120`, log in, and set `KOMODO_DISABLE_USER_REGISTRATION=true` in `compose.env`.
4. In Komodo UI -> **Settings -> Variables**, add:
   - `DKR_NETBIRD_HOST` (e.g. `ffm1-prod-dkr-0001.netbird.cloud` or its NetBird IP)
   - `DKR_VPC_IP` (from `terraform output dkr_vpc_ip`)
5. In Komodo UI -> **Resource Syncs**, create a sync pointing to `emmaknijn/infrastructure` (`main`) with path `komodo/resources.toml`, run the sync, and deploy `caddy`.

### 5. Phase 2 — Detach & Reattach Existing Block Storage (Cutover)
1. On your **old 4GB VPS**, stop containers writing to block storage and cleanly unmount it:
   ```bash
   sudo umount /mnt/data   # adjust mount path if different
   ```
2. In `terraform/terraform.tfvars`, set `attach_block_storage = true` (and confirm `block_storage_size_gb` + `block_storage_label` match your existing volume).
3. Import your existing block storage into Terraform state and apply:
   ```bash
   cd terraform
   terraform import 'vultr_block_storage.dkr_data[0]' <EXISTING_BLOCK_STORAGE_ID>
   terraform plan   # Verify ONLY `attached_to_instance` changes — ZERO destroys!
   terraform apply
   ```
4. On `ffm1-prod-dkr-0001` (via NetBird SSH), verify the disk attached and mount it:
   ```bash
   lsblk
   sudo mount /dev/vdb1 /mnt/data   # future reboots mount automatically via cloud-config
   ```
5. Start your app stacks via Komodo, update DNS A/AAAA records for `knijn.one` and `knijn.space` to `terraform output prx_public_ip` / `prx_public_ipv6`, verify everything works, and then delete your old Vultr VPSes.

---

## Day-2 Operations

### Upgrading Kairos OS (In-Place, No ISO Needed)
Whenever you push changes to `kairos/Dockerfile`, GitHub Actions publishes a new OCI image. Upgrade any node in-place over NetBird SSH:
```bash
sudo kairos-agent upgrade --source oci:ghcr.io/emmaknijn/infrastructure-kairos:latest
sudo reboot
```

### Backups to Your Local Machine over NetBird
Pull `/mnt/data` (from `ffm1-prod-dkr-0001`) and `/usr/local/komodo/backups` (from `ffm1-prod-prx-0001`) directly to your laptop or desktop over NetBird:
```bash
rsync -avz --delete emma@ffm1-prod-dkr-0001.netbird.cloud:/mnt/data/ ~/backups/knijn-dkr/
rsync -avz emma@ffm1-prod-prx-0001.netbird.cloud:/usr/local/komodo/backups/ ~/backups/knijn-komodo/
```
