# Image cloud officielle d'Ubuntu, téléchargée par Proxmox lui-même
resource "proxmox_download_file" "ubuntu" {
  content_type = "import"
  datastore_id = "local"
  node_name    = var.pve_node
  url          = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  file_name    = "noble-server-cloudimg-amd64.qcow2"
  overwrite    = false
}

# Une seule ressource décrit tous les nœuds : ils sont identiques par construction
resource "proxmox_virtual_environment_vm" "noeud" {
  for_each = var.noeuds

  name            = each.key
  vm_id           = each.value.vm_id
  node_name       = var.pve_node
  description     = "Nœud du cluster Kubernetes, géré par Terraform"
  tags            = ["college", "k3s", "terraform"]
  on_boot         = true
  stop_on_destroy = true

  cpu {
    cores = var.vcpu
    type  = "host"
  }

  memory {
    dedicated = var.memoire_mo
  }

  disk {
    datastore_id = var.stockage_vm
    import_from  = proxmox_download_file.ubuntu.id
    interface    = "scsi0"
    size         = var.disque_go
    discard      = "on"
  }

  network_device {
    bridge = var.pont
  }

  operating_system {
    type = "l26"
  }

  serial_device {}

  initialization {
    datastore_id = var.stockage_vm

    ip_config {
      ipv4 {
        address = "${each.value.ip}/${var.prefixe}"
        gateway = var.passerelle
      }
    }

    dns {
      servers = var.dns
    }

    user_account {
      username = "devops"
      keys     = [trimspace(file(pathexpand(var.cle_ssh_publique)))]
    }
  }
}

# L'inventaire Ansible est produit à partir des VM réellement créées
resource "local_file" "inventaire" {
  filename        = "${path.module}/../ansible/inventaire.yml"
  file_permission = "0644"
  content = templatefile("${path.module}/inventaire.yml.tftpl", {
    noeuds = var.noeuds
    pve_ip = var.pve_ip
  })

  depends_on = [proxmox_virtual_environment_vm.noeud]
}

output "noeuds" {
  value = { for nom, n in var.noeuds : nom => n.ip }
}
