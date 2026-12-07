# One-off: bring VMs that already exist in Proxmox back under Terraform,
# after the state file was lost. Delete this file once an apply has succeeded.
# ID format for telmate/proxmox: <node>/qemu/<vmid>

import {
  to = module.nirajan_infra.proxmox_vm_qemu.ubuntu_server["crm-kopu"]
  id = "nj/qemu/801"
}

import {
  to = module.nirajan_infra.proxmox_vm_qemu.ubuntu_server["ai-kopu"]
  id = "nj/qemu/802"
}

import {
  to = module.nirajan_infra.proxmox_vm_qemu.ubuntu_server["boysunited"]
  id = "nj/qemu/803"
}

import {
  to = module.nirajan_infra.proxmox_vm_qemu.ubuntu_server["nepsight-tech"]
  id = "nj/qemu/904"
}
