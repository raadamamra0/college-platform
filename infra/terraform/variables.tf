variable "pve_node" {
  description = "Nom de l'hôte Proxmox (affiché dans l'interface web)"
  type        = string
  default     = "pve"
}

variable "pve_ip" {
  description = "Adresse IP de l'hôte Proxmox"
  type        = string
}

variable "noeuds" {
  description = "Nœuds du cluster : nom => VMID et adresse IP"
  type = map(object({
    vm_id = number
    ip    = string
  }))

  validation {
    condition     = length(var.noeuds) % 2 == 1
    error_message = "Le quorum etcd demande un nombre impair de nœuds."
  }
}

variable "prefixe" {
  description = "Longueur du préfixe réseau"
  type        = number
  default     = 24
}

variable "passerelle" {
  description = "Passerelle du réseau"
  type        = string
}

variable "dns" {
  description = "Serveurs DNS"
  type        = list(string)
  default     = ["1.1.1.1", "9.9.9.9"]
}

variable "vcpu" {
  type    = number
  default = 2
}

variable "memoire_mo" {
  description = "Mémoire par nœud, en Mo"
  type        = number
  default     = 3072
}

variable "disque_go" {
  type    = number
  default = 40
}

variable "stockage_vm" {
  description = "Stockage Proxmox des disques de VM"
  type        = string
  default     = "local-lvm"
}

variable "pont" {
  description = "Pont réseau Proxmox"
  type        = string
  default     = "vmbr0"
}

variable "cle_ssh_publique" {
  description = "Chemin de la clé publique d'administration"
  type        = string
  default     = "~/.ssh/college.pub"
}
