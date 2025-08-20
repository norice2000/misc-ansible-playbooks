
variable "build_timestamp" {
  type    = string
  default = "${env("BUILD_TIMESTAMP")}"
}

variable "ci_user" {
  type    = string
  default = "${env("GITLAB_USER_EMAIL")}"
}

variable "commitsha" {
  type    = string
  default = "${env("CI_COMMIT_SHORT_SHA")}"
}

variable "iso_ds" {
  type    = string
  default = "${env("VSPHERE_ISO_DS")}"
}

variable "iso_folder" {
  type    = string
  default = "${env("ISO_FOLDER")}"
}

variable "os_name" {
  type    = string
  default = "${env("OS_NAME")}"
}

variable "os_pass" {
  type    = string
  default = "${env("OS_PASSWORD")}"
}

variable "os_user" {
  type    = string
  default = "${env("OS_USER")}"
}

variable "project_url" {
  type    = string
  default = "${env("CI_PROJECT_URL")}"
}

variable "source_template" {
  type    = string
  default = "${env("SOURCE_TEMPLATE")}"
}

variable "vsphere_cluster" {
  type    = string
  default = "${env("VSPHERE_CLUSTER")}"
}

variable "vsphere_dc" {
  type    = string
  default = "${env("VSPHERE_DATACENTER")}"
}

variable "vsphere_ds" {
  type    = string
  default = "${env("VSPHERE_DATASTORE")}"
}

variable "vsphere_folder" {
  type    = string
  default = "${env("VSPHERE_FOLDER")}"
}

variable "vsphere_network" {
  type    = string
  default = "${env("VSPHERE_NETWORK")}"
}

variable "vsphere_os_type" {
  type    = string
  default = "windows9Server64Guest"
}

variable "vsphere_password" {
  type    = string
  default = "${env("VSPHERE_PASSWORD")}"
}

variable "vsphere_resourcepool" {
  type    = string
  default = "${env("VSPHERE_RESOURCE_POOL")}"
}

variable "vsphere_username" {
  type    = string
  default = "${env("VSPHERE_USER")}"
}

variable "static_mac" {
  type    = string
  default = "${env("STATIC_MAC")}"
}

variable "vsphere_vc" {
  type    = string
  default = "${env("VSPHERE_VCENTER")}"
}
# The "legacy_isotime" function has been provided for backwards compatability, but we recommend switching to the timestamp and formatdate functions.

source "vsphere-iso" "windows_server" {
  CPUs         = 8
  RAM          = 16384
  cluster      = "${var.vsphere_cluster}"
  commcator = "winrm"
  configuration_parameters = {
    "mem.hotadd"  = "true"
    "vcpu.hotadd" = "true"
  }
  convert_to_template  = true
  datacenter           = "${var.vsphere_dc}"
  datastore            = "${var.vsphere_ds}"
  disk_controller_type = ["lsilogic-sas"]
  floppy_files         = ["./setup", "${var.os_name}"]
  folder               = "${var.vsphere_folder}"
  guest_os_type        = "${var.vsphere_os_type}"
  insecure_connection  = true
  iso_paths            = ["[${var.iso_ds}] ${var.iso_folder}/${var.os_name}.iso"]
  network_adapters {
    network      = "${var.vsphere_network}"
    network_card = "vmxnet3"
    mac_address = "${var.static_mac}"
  }
  notes         = "Build Date: ${legacy_isotime("2006-01-02")}\nBuilt From Commit: ${var.commitsha}\nTriggered By User: ${var.ci_user}\nFrom Project: ${var.project_url}"
  password      = "${var.vsphere_password}"
  resource_pool = "${var.vsphere_resourcepool}"
  storage {
    disk_size             = 50000
    disk_thin_provisioned = true
  }
  username       = "${var.vsphere_username}"
  vcenter_server = "${var.vsphere_vc}"
  vm_name        = "${var.os_name}-${var.commitsha}"
  vm_version     = 10
  winrm_insecure = true
  winrm_password = "${var.os_pass}"
  winrm_port     = 5985
  winrm_timeout  = "180m"
  winrm_use_ntlm = true
  winrm_username = "${var.os_user}"
  # winrm_use_ssl         = true
  #vmx_data = {}
  #vmx_remove_ethernet_interfaces = true

}

build {
  sources = ["source.vsphere-iso.windows_server"]

}


## 00:50:56:8d:c5:6d