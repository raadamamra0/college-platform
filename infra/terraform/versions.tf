terraform {
  required_version = ">= 1.9"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.127.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

# L'adresse et le jeton viennent des variables d'environnement
# PROXMOX_VE_ENDPOINT et PROXMOX_VE_API_TOKEN : aucun secret dans Git.
provider "proxmox" {
  insecure = true # certificat auto-signé de Proxmox en réseau local
}
