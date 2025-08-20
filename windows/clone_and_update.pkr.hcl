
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

variable "vsphere_vc" {
  type    = string
  default = "${env("VSPHERE_VCENTER")}"
}


source "vsphere-clone" "windows_server" {
  cluster      = "${var.vsphere_cluster}"
  commcator = "winrm"
  configuration_parameters = {
    "mem.hotadd"  = "true"
    "vcpu.hotadd" = "true"
    "ctkEnabled" = "true"
  }
  convert_to_template   = true
  datacenter            = "${var.vsphere_dc}"
  datastore             = "${var.vsphere_ds}"
  folder                = "${var.vsphere_folder}"
  insecure_connection   = true
  password              = "${var.vsphere_password}"
  resource_pool         = "${var.vsphere_resourcepool}"
  shutdown_timeout      = "120m"
  template              = "${var.os_name}-${var.commitsha}"
  username              = "${var.vsphere_username}"
  vcenter_server        = "${var.vsphere_vc}"
  vm_name               = "${var.os_name}-next"
  winrm_insecure        = true
  winrm_password        = "${var.os_pass}"
  winrm_port            = 5985
  # winrm_use_ssl         = true
  winrm_timeout         = "180m"
  winrm_use_ntlm        = true
  winrm_username        = "${var.os_user}"
  tools_upgrade_policy = true
#  network_adapters {
#    network      = "${var.vsphere_network}"
#    network_card = "vmxnet3"
#    mac_address = "${var.static_mac}"
#  }
#  vmx_data = {}
#  vmx_remove_ethernet_interfaces = true

}

packer {
  required_plugins {
    windows-update = {
      version = "0.14.1"
      source = "github.com/rgl/windows-update"
    }
  }
}

build {
  sources = ["source.vsphere-clone.windows_server"]
  provisioner "windows-update" {
    search_criteria = "IsInstalled=0"
    filters = [
      "exclude:$_.Title -like '*Preview*'",
      "exclude:$_.Title -like '*VMWare*'",
      "include:$true",
    ]
  }
  provisioner "windows-update" {
    search_criteria = "IsInstalled=0"
    filters = [
      "exclude:$_.Title -like '*Preview*'",
      "exclude:$_.Title -like '*VMWare*'",
      "include:$true",
    ]
  }

#    provisioner "ansible" {
#      playbook_file = "./playbooks/os/updates.yaml"
#      host_alias = "${var.os_name}..."
#      # Explicitly set to false so ansible uses the host_alias for the inventory host
#      use_proxy = false
#    }
}