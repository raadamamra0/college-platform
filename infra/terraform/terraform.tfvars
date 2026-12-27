pve_node   = "pve"
pve_ip     = "192.168.20.5"
passerelle = "192.168.20.2" # .2 avec le réseau NAT de VMware

noeuds = {
  k3s-1 = { vm_id = 201, ip = "192.168.20.11" }
  k3s-2 = { vm_id = 202, ip = "192.168.20.12" }
  k3s-3 = { vm_id = 203, ip = "192.168.20.13" }
}

# Proxmox dans VMware sur un PC de 16 Go : 3072.
# Proxmox seul sur une machine de 16 Go : 4096. Hôte de 32 Go : 6144.
memoire_mo = 3072
