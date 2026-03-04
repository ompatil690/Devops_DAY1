terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.34.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

# VPC
resource "aws_vpc" "devops_vpc" {
  cidr_block           = "171.0.0.0/16"
  enable_dns_hostnames = true

  tags = {
    Name = "Devops_VPC"
  }
}

# Subnet 1
resource "aws_subnet" "public_subnet1" {
  vpc_id                  = aws_vpc.devops_vpc.id
  cidr_block              = "171.0.1.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "Devops_Public_Subnet1"
  }
}

# Subnet 2
resource "aws_subnet" "public_subnet2" {
  vpc_id                  = aws_vpc.devops_vpc.id
  cidr_block              = "171.0.2.0/24"
  availability_zone       = "ap-south-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "Devops_Public_Subnet2"
  }
}

# Subnet 3
resource "aws_subnet" "public_subnet3" {
  vpc_id                  = aws_vpc.devops_vpc.id
  cidr_block              = "171.0.3.0/24"
  availability_zone       = "ap-south-1c"
  map_public_ip_on_launch = true

  tags = {
    Name = "Devops_Public_Subnet3"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.devops_vpc.id

  tags = {
    Name = "Devops_IGW"
  }
}

# Route Table
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.devops_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "Devops_Public_RT"
  }
}

# Route Table Association
resource "aws_route_table_association" "rta1" {
  subnet_id      = aws_subnet.public_subnet1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "rta2" {
  subnet_id      = aws_subnet.public_subnet2.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "rta3" {
  subnet_id      = aws_subnet.public_subnet3.id
  route_table_id = aws_route_table.public_rt.id
}

# Security Group
resource "aws_security_group" "web_sg" {
  name        = "Devops_SG"
  description = "Allow HTTP and SSH"
  vpc_id      = aws_vpc.devops_vpc.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Devops_SG"
  }
}

resource "aws_key_pair" "Devops_Key" {
  key_name   = "Devops_Key"
  public_key = file("terrakey.pub")
}


# EC2 Instance
resource "aws_instance" "web_instance" {
  ami                    = "ami-019715e0d74f695be"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_subnet1.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  key_name               = aws_key_pair.Devops_Key.key_name
  user_data              = file("om.sh")

  tags = {
    Name = "Devops_Web_Server"
  }
}

# Outputs
output "public_ip" {
  value = aws_instance.web_instance.public_ip
}

output "public_dns" {
  value = aws_instance.web_instance.public_dns
}