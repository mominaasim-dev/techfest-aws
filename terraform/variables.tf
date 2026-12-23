variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix used in resource names and tags"
  type        = string
  default     = "techfest"
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "One CIDR block per public subnet"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) >= 2
    error_message = "At least two public subnets are required."
  }
}

variable "instance_type" {
  description = "EC2 instance size"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t2.micro", "t3.micro"], var.instance_type)
    error_message = "Only t2.micro or t3.micro are allowed to keep cost low."
  }
}

variable "server_count" {
  description = "Number of web servers"
  type        = number
  default     = 2

  validation {
    condition     = var.server_count >= 2 && var.server_count <= 4
    error_message = "server_count must be between 2 and 4."
  }
}

variable "my_ip_cidr" {
  description = "Your public IP followed by /32. Only this address may use SSH."
  type        = string

  validation {
    condition     = can(cidrhost(var.my_ip_cidr, 0)) && endswith(var.my_ip_cidr, "/32")
    error_message = "my_ip_cidr must look like 203.0.113.10/32."
  }
}

variable "public_key_path" {
  description = "Path of the SSH public key"
  type        = string
  default     = "~/.ssh/techfest_key.pub"
}
