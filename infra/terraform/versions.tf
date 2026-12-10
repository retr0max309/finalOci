terraform {
  required_version = ">= 1.12.0"
  backend "oci" {
    bucket    = "portafolio-max-tfstate-20261122"
    namespace = "gryos5ba7doe"
    key       = "finaloci/terraform.tfstate"
    region    = "sa-saopaulo-1"
  }
  required_providers {
    oci = { source = "oracle/oci", version = "~> 7.0" }
  }
}
provider "oci" { region = var.region }

variable "region" { type = string }
variable "tenancy_ocid" { type = string }
variable "ssh_ingress_cidr" { type = string }
variable "image_ocid" { type = string }
variable "ssh_public_key" { type = string }
