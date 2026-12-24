variable "instances" {
  description = "EC2 instance configurations"

  type = map(object({
    ami_id        = string
    instance_type = string
    subnet_key    = string
    private_ip    = string
    sg_key        = string
    key_pair      = string
    instance_name = string

    ssh_user = string
    commands = list(string)

  }))
}

variable "subnet_ids" {
  description = "Subnet IDs from VPC module"
  type        = map(string)
}

variable "security_group_ids" {
  description = "Security Group IDs from Security Group module"
  type        = map(string)
}

variable "key_pair_names" {
  description = "Key Pair names from Key Pair module"
  type        = map(string)
}

variable "private_key_pems" {
  description = "Private key PEM contents from Key Pair module"
  type        = map(string)
  sensitive   = true
}
