provider "aws" {
    region = "us-east-1"
}



variable "block" {
    description = "net ranges for infrastructure resources"
    type = list(string)
}

variable "az-zone" {
    description = "compartment zones for subnets"
}

variable "env" {
    description = "server environment"
    type = string
}

variable "config" {
    description = "server configuration"
}

resource "aws_vpc" "vpc-1" {
    cidr_block = var.block[0]
}

resource "aws_subnet" "subnet-1" {
    vpc_id = aws_vpc.vpc-1.id 
    cidr_block = var.block[1]
    availability_zone = var.az-zone
}

resource "aws_internet_gateway" "app-igw" {
    vpc_id = aws_vpc.vpc-1.id
}

resource "aws_route_table" "app-rtb" {
    vpc_id = aws_vpc.vpc-1.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.app-igw.id
    }
    tags ={
        Name = "${var.env}-rtb"
    }
}

resource "aws_route_table_association" "rtb-a" {

    subnet_id = aws_subnet.subnet-1.id
    route_table_id = aws_route_table.app-rtb.id 
}

resource "aws_security_group" "app-sg" {
    name = "app-sg" 
    vpc_id = aws_vpc.vpc-1.id
    ingress {
        description = "SSH" 
        from_port = 22
        to_port = 22
        protocol = "TCP"
        cidr_blocks = ["0.0.0.0/0"]
    }
    egress {
        description = "outbound traffic"
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = [var.block[2]]
    }
    tags = {
        Name = "${var.env}-sg"
    }
}

data "aws_ami" "main_ami" {
    most_recent = true 
    owners = ["self"]

    filter {
        name = "name"
        values = ["Devops-Jenkins"]
    }
}

resource "aws_instance" "dev_server" {
    subnet_id = aws_subnet.subnet-1.id
    ami = data.aws_ami.main_ami.id
    instance_type = "t3.micro"

    vpc_security_group_ids = [
        aws_security_group.app-sg.id
    ]
    associate_public_ip_address = true 

    key_name = "aws-key"

    user_data = file(var.config)

    tags = {
        Name = "${var.env}_server"
    }
}

output "instance_ip" {
    value = aws_instance.dev_server.public_ip
}
