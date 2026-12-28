variable "region" {
  description = "AWS region for all resources"
  type        = string
  default     = "eu-central-1"
}

variable "my_ip" {
  description = "My public IP in CIDR notation (x.x.x.x/32), allowed to SSH and reach the Kubernetes API"
  type        = string
}