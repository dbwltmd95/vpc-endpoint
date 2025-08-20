# # VPC
# resource "aws_vpc" "vpc" {
#   cidr_block       = "10.0.0.0/16"
#   instance_tenancy = "default"
#
#   tags = {
#     Name = "yjs-vpc"
#   }
# }
#
# # Subnet
# resource "aws_subnet" "pub_sub_az1" {
#   vpc_id = aws_vpc.vpc.id
#   cidr_block = "10.0.1.0/24"
#   availability_zone = "ap-northeast-2a"
#   tags = {
#     Name = "yjs-pub-az1"
#   }
# }
#
# resource "aws_subnet" "pub_sub_az3" {
#   vpc_id = aws_vpc.vpc.id
#   cidr_block = "10.0.2.0/24"
#   availability_zone = "ap-northeast-2c"
#   tags = {
#     Name = "yjs-pub-az3"
#   }
# }
#
# resource "aws_subnet" "pri_sub_az1" {
#   vpc_id = aws_vpc.vpc.id
#   cidr_block = "10.0.3.0/24"
#   availability_zone = "ap-northeast-2a"
#   tags = {
#     Name = "yjs-pri-az1"
#   }
# }
#
# resource "aws_subnet" "pri_sub_az3" {
#   vpc_id = aws_vpc.vpc.id
#   cidr_block = "10.0.4.0/24"
#   availability_zone = "ap-northeast-2c"
#   tags = {
#     Name = "yjs-pri-az3"
#   }
# }
#
# # Internet Gateway
# resource "aws_internet_gateway" "igw" {
#   vpc_id = aws_vpc.vpc.id
#   tags = {
#     Name = "yjs-igw"
#   }
# }
#
# # Nat Gateway
# resource "aws_eip" "eip-nat" {
#   domain = "vpc"
# }
#
# resource "aws_nat_gateway" "nat" {
#   subnet_id = aws_subnet.pub_sub_az1.id
#   allocation_id = aws_eip.eip-nat.id
#   tags = {
#     Name = "yjs-nat"
#   }
# }
#
# # Routing Table
# resource "aws_route_table" "pub_rt" {
#   vpc_id = aws_vpc.vpc.id
#
#   route {
#     cidr_block = "0.0.0.0/0"
#     gateway_id = aws_internet_gateway.igw.id
#   }
#
#   tags = {
#     Name = "yjs-pub-rt"
#   }
# }
#
# resource "aws_route_table_association" "pub-rt-association-1" {
#   subnet_id      = aws_subnet.pub_sub_az1.id
#   route_table_id = aws_route_table.pub_rt.id
# }
#
# resource "aws_route_table_association" "pub-rt-association-3" {
#   subnet_id      = aws_subnet.pub_sub_az3.id
#   route_table_id = aws_route_table.pub_rt.id
# }
#
# resource "aws_route_table" "pri_rt" {
#   vpc_id = aws_vpc.vpc.id
#
#   route {
#     cidr_block = "0.0.0.0/0"
#     nat_gateway_id = aws_nat_gateway.nat.id
#   }
#
#   tags = {
#     Name = "yjs-pri-rt"
#   }
# }
#
# resource "aws_route_table_association" "pri-rt-association-1" {
#   subnet_id      = aws_subnet.pri_sub_az1.id
#   route_table_id = aws_route_table.pri_rt.id
# }
#
# resource "aws_route_table_association" "pri-rt-association-3" {
#   subnet_id      = aws_subnet.pri_sub_az3.id
#   route_table_id = aws_route_table.pri_rt.id
# }
#
# # Key
# resource "tls_private_key" "key" {
#   algorithm = "RSA"
#   rsa_bits  = 2048  # 2048비트 RSA 키를 생성
# }
#
# resource "aws_key_pair" "key_pair" {
#   key_name   = "yjs-key"
#   public_key = tls_private_key.key.public_key_openssh
# }
#
# resource "local_file" "key_file" {
#   filename = "./yjs-key.pem"
#   content = tls_private_key.key.private_key_pem
#   file_permission = "600"
# }
#
# # IAM Role + Instance Profile
# resource "aws_iam_role" "ec2_role" {
#   assume_role_policy = data.aws_iam_policy_document.instance_assume_role_policy.json
#   name = "yjs-ec2-role"
# }
#
# resource "aws_iam_role_policy_attachment" "ec2_role_attach" {
#   role       = aws_iam_role.ec2_role.name
#   policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
# }
#
# resource "aws_iam_instance_profile" "ec2_profile" {
#   name = "yjs-ec2-profile"
#   role = aws_iam_role.ec2_role.name
# }
#
# # Security Group
# resource "aws_security_group" "ec2_sg" {
#   name        = "yjs-ec2-sg"
#   vpc_id      = aws_vpc.vpc.id
#   tags = {
#     Name = "yjs-ec2-sg"
#   }
# }
#
# resource "aws_vpc_security_group_ingress_rule" "ec2_ingress_22" {
#   security_group_id = aws_security_group.ec2_sg.id
#   cidr_ipv4         = format("%s/32",trimspace(data.http.my_ip.response_body))
#   from_port         = 22
#   ip_protocol       = "tcp"
#   to_port           = 22
# }
#
# resource "aws_vpc_security_group_egress_rule" "ec2_egress_all" {
#   security_group_id = aws_security_group.ec2_sg.id
#   cidr_ipv4         = "0.0.0.0/0"
#   ip_protocol       = "-1"
# }
#
# # Bastion
# resource "aws_instance" "bastion" {
#   ami           = "ami-0897f20d7e803af8f"
#   instance_type = "t3.micro"
#   subnet_id = aws_subnet.pub_sub_az1.id
#   key_name = aws_key_pair.key_pair.key_name
#   iam_instance_profile = aws_iam_instance_profile.ec2_profile.id
#   security_groups = [aws_security_group.ec2_sg.id]
#   associate_public_ip_address = "true"
#
#   tags = {
#     Name = "yjs-bastion"
#   }
# }
#
# # Private Instance
# resource "aws_instance" "test" {
#   ami           = "ami-0897f20d7e803af8f"
#   instance_type = "t3.micro"
#   subnet_id = aws_subnet.pri_sub_az1.id
#   key_name = aws_key_pair.key_pair.key_name
#   iam_instance_profile = aws_iam_instance_profile.ec2_profile.id
#   security_groups = [aws_security_group.ec2_sg.id]
#   associate_public_ip_address = "false"
#
#   tags = {
#     Name = "yjs-test"
#   }
# }