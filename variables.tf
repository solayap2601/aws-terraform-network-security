variable "allowed_ip_range" {
  description = "List of IP address ranges for secure access"
  type        = list(string)
}

variable "vpc_id" {
  description = "VPC ID for the infrastructure"
  type        = string
}

variable "public_instance_id" {
  description = "Public EC2 instance ID"
  type        = string
}

variable "private_instance_id" {
  description = "Private EC2 instance ID"
  type        = string
}

variable "project_id" {
  description = "Project identifier for resource naming"
  type        = string
}