terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_key_pair" "ansible_key" {
  key_name   = "lab8-ansible-key"
  public_key = file("../ansiblework/ansible_key.pub")
}

resource "aws_security_group" "ansible_lab_sg" {
  name        = "ansible-lab-sg"
  description = "Allow SSH, HTTP and internal cluster traffic"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"
    self      = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

locals {
  nodes = toset(["lb01", "app01", "app02"])
}

resource "aws_instance" "lab_nodes" {
  for_each               = local.nodes
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.ansible_key.key_name
  vpc_security_group_ids = [aws_security_group.ansible_lab_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              useradd -m -s /bin/bash ansible
              echo "ansible ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/ansible
              mkdir -p /home/ansible/.ssh
              cp /home/ubuntu/.ssh/authorized_keys /home/ansible/.ssh/authorized_keys
              chown -R ansible:ansible /home/ansible/.ssh
              chmod 700 /home/ansible/.ssh
              chmod 600 /home/ansible/.ssh/authorized_keys
              EOF

  tags = {
    Name = "Lab8-${each.key}"
  }
}

output "public_ips" {
  value = { for k, v in aws_instance.lab_nodes : k => v.public_ip }
}
