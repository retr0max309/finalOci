data "oci_identity_availability_domain" "ad1" {
  compartment_id = var.tenancy_ocid
  ad_number      = 1
}
resource "oci_core_vcn" "main" {
  compartment_id = var.tenancy_ocid
  cidr_blocks    = ["10.43.0.0/16"]
  display_name   = "finaloci-vcn"
  dns_label      = "finaloci"
}
resource "oci_core_internet_gateway" "main" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.main.id
  enabled        = true
  display_name   = "finaloci-gateway"
}
resource "oci_core_route_table" "main" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.main.id
  display_name   = "finaloci-routes"
  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.main.id
  }
}
resource "oci_core_security_list" "main" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.main.id
  display_name   = "finaloci-security"
  ingress_security_rules {
    protocol = "6"
    source   = var.ssh_ingress_cidr
    tcp_options {
      min = 22
      max = 22
    }
  }
  ingress_security_rules {
    protocol = "6"
    source   = "0.0.0.0/0"
    tcp_options {
      min = 80
      max = 80
    }
  }
  egress_security_rules {
    protocol    = "all"
    destination = "0.0.0.0/0"
  }
}
resource "oci_core_subnet" "main" {
  compartment_id             = var.tenancy_ocid
  vcn_id                     = oci_core_vcn.main.id
  cidr_block                 = "10.43.1.0/24"
  display_name               = "finaloci-public-subnet"
  route_table_id             = oci_core_route_table.main.id
  security_list_ids          = [oci_core_security_list.main.id]
  prohibit_public_ip_on_vnic = false
}
resource "oci_core_instance" "main" {
  compartment_id      = var.tenancy_ocid
  availability_domain = data.oci_identity_availability_domain.ad1.name
  display_name        = "finalOci"
  shape               = "VM.Standard.E3.Flex"
  shape_config {
    ocpus         = 1
    memory_in_gbs = 8
  }
  source_details {
    source_type             = "image"
    source_id               = var.image_ocid
    boot_volume_size_in_gbs = 50
  }
  create_vnic_details {
    subnet_id        = oci_core_subnet.main.id
    assign_public_ip = true
  }
  metadata = {
    ssh_authorized_keys = var.ssh_public_key
    user_data           = base64encode(file("${path.module}/../../scripts/cloud-init.yaml"))
  }
}
output "public_ip" { value = oci_core_instance.main.public_ip }
output "instance_ocid" { value = oci_core_instance.main.id }

resource "oci_identity_dynamic_group" "agent" {
  compartment_id = var.tenancy_ocid
  name           = "finaloci_agent"
  description    = "OCI Run Command for finalOci"
  matching_rule  = "instance.id = '${oci_core_instance.main.id}'"
}
resource "oci_identity_policy" "agent" {
  compartment_id = var.tenancy_ocid
  name           = "finaloci_run_command"
  description    = "Allow finalOci agent to run its commands"
  statements = [
    "Allow dynamic-group ${oci_identity_dynamic_group.agent.name} to use instance-agent-command-execution-family in tenancy where request.instance.id=target.instance.id"
  ]
}
