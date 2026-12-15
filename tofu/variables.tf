variable "proxmox_endpoint" {
  description = "Proxmox VE API endpoint"
  type        = string
}

variable "proxmox_insecure" {
  description = "Disable Proxmox API TLS certificate verification"
  type        = bool
  default     = false
}

variable "proxmox_node" {
  description = "Target Proxmox node"
  type        = string
}

variable "proxmox_pool" {
  description = "Resource pool for managed infrastructure"
  type        = string
}

variable "proxmox_datastore" {
  description = "Datastore for container disks"
  type        = string
}

variable "proxmox_bridge" {
  description = "Network bridge for managed containers"
  type        = string
}

variable "debian_template" {
  description = "Debian LXC template file identifier"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key for managed hosts"
  type        = string
}

variable "sentinel_vm_id" {
  description = "Proxmox container ID for Sentinel"
  type        = number
}
