terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region     = "us-east-1"
  access_key = ""
  secret_key = ""
}

variable "instance_type" {
  default = "t3.micro"
}

resource "aws_instance" "ec2_instance" {
  # Актуальний Amazon Linux 2023 AMI для us-east-1 (N. Virginia)
  ami           = "ami-0c7217cdde317cfec"
  instance_type = var.instance_type

  tags = {
    Name = "Lab7-Terraform-Instance"
  }
}

output "public_ip" {
  value = aws_instance.ec2_instance.public_ip
}