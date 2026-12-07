resource "proxmox_vm_qemu" "ubuntu_server" {
  for_each    = var.vms
  name        = each.key
  target_node = var.target_node
  memory      = each.value.memory
  vmid        = each.value.vmid
  
  clone       = "ubuntu-jammy-template"
  full_clone  = true


  # Hardware Settings
  scsihw   = "virtio-scsi-pci"
  boot     = "order=scsi0"
  agent    = 1 
  # memory   = var.memory_mb

  cpu { 
        cores = var.cpu_cores
        type = "host"
        }

  # Disk Configuration (Note: slot must be a number)
  disk {
    slot    = "scsi0"           
    size    = var.disk_size
    type    = "disk"      
    storage = "local-lvm"
  }

  # Cloud-Init Drive
  disk {
    slot    = "ide1"         
    type    = "cloudinit"
    storage = "local-lvm"
    size    = "1M"
  }

  # Network Configuration
  network {
    id = 0
    model  = "virtio"
    bridge = "vmbr0"
  }

  # Cloud-Init Settings
  os_type      = "cloud-init"
  ipconfig0    = "ip=dhcp"
  ciuser       = var.admin_user
  cipassword   = var.admin_password

  # Display Settings
  vga { type = "serial0" }
  
  serial {
    id   = 0
    type = "socket" # 'type' is required by the provider
  }

  # Imported VMs don't carry clone/disk/cloud-init info in state, and some
  # settings are managed in the Proxmox UI. Ignoring these stops Terraform
  # from destroying/rebuilding or reconfiguring existing VMs.
  # Only affects updates; new VMs are still created with the values above.
  lifecycle {
    ignore_changes = [
      clone,
      full_clone,
      disk,
      disks,
      cipassword,
      ciuser,
      tags,
      vm_state,
      hastate,
      start_at_node_boot,
      hotplug,
      qemu_os,
      vga,
      startup_shutdown,
    ]
  }

  # --- Provisioning ---

  # 1. Wait for SSH to be ready
  provisioner "remote-exec" {
    inline = ["echo 'SSH is ready'"]

    connection {
      type     = "ssh"
      user     = var.admin_user
      password = var.admin_password
      host     = self.ssh_host
    }
  }

  # 2. Run Ansible from WSL
  # provisioner "local-exec" {
  #     command = <<EOT
  #       export ANSIBLE_HOST_KEY_CHECKING=False
  #       export SSHPASS='${var.admin_password}'
        
  #       ansible-playbook -i ${self.ssh_host}, \
  #       -u ${var.admin_user} \
  #       --ssh-common-args '-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null' \
  #       --extra-vars "ansible_password=${var.admin_password} ansible_become_password=${var.admin_password} docker_image=${var.docker_image}" \
  #       ../../ansible/site.yml
  #     EOT
  #   }

      # 3. Run Second Ansible Playbook without custom variables
  provisioner "local-exec" {
    command = <<EOT
      export ANSIBLE_HOST_KEY_CHECKING=False
      export SSHPASS='${var.admin_password}'
      
      ansible-playbook -i ${self.ssh_host}, \
      -u ${var.admin_user} \
      --ssh-common-args '-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null' \
      --extra-vars "ansible_password=${var.admin_password} ansible_become_password=${var.admin_password}" \
      ../../ansible/envsetupforkopuapps.yml
    EOT
  }

}