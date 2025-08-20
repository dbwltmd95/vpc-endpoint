# # VPC 생성
# resource "aws_vpc" "vpc" {
#   cidr_block       = "10.0.0.0/16"
#   enable_dns_support = "true"
#   enable_dns_hostnames = "true"
#
#   tags = {
#     Name = "yjs-vpc"
#   }
# }
#
# # Subnet 생성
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
# # EC2에 적용할 IAM Role + Instance Profile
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
# # EC2에 적용할 Security Group
# resource "aws_security_group" "ec2_sg" {
#   name        = "yjs-ec2-sg"
#   vpc_id      = aws_vpc.vpc.id
#   tags = {
#     Name = "yjs-ec2-sg"
#   }
# }
#
# resource "aws_vpc_security_group_egress_rule" "ec2_egress_all" {
#   security_group_id = aws_security_group.ec2_sg.id
#   cidr_ipv4         = "0.0.0.0/0"
#   ip_protocol       = "-1"
# }
#
# # VPC Endpoint에 적용할 Security Group
# resource "aws_security_group" "ssm_ep_sg" {
#   name        = "yjs-ep-sg"
#   vpc_id      = aws_vpc.vpc.id
#   tags = {
#     Name = "yjs-ep-sg"
#   }
# }
#
# resource "aws_vpc_security_group_ingress_rule" "ssm_ep_ingress_443" {
#   security_group_id = aws_security_group.ssm_ep_sg.id
#   referenced_security_group_id = aws_security_group.ec2_sg.id
#   # cidr_ipv4         = "0.0.0.0/0"
#   from_port         = 443
#   ip_protocol       = "tcp"
#   to_port           = 443
# }
#
# resource "aws_vpc_security_group_egress_rule" "ssm_ep_egress_all" {
#   security_group_id = aws_security_group.ssm_ep_sg.id
#   cidr_ipv4         = "0.0.0.0/0"
#   ip_protocol       = "-1"
# }
#
# # VPC EndPoint
# resource "aws_vpc_endpoint" "ep_ssm_ssm" {
#   vpc_id       = aws_vpc.vpc.id
#   vpc_endpoint_type = "Interface"
#   private_dns_enabled = true
#   service_name = "com.amazonaws.ap-northeast-2.ssm"
#   security_group_ids = [aws_security_group.ssm_ep_sg.id]
#   # subnet_ids = [aws_subnet.pri_sub_az1.id]
#   tags = {
#     Name = "yjs-ep-ssm-ssm"
#   }
# }
#
# resource "aws_vpc_endpoint" "ep_ssm_ssmmessage" {
#   vpc_id       = aws_vpc.vpc.id
#   vpc_endpoint_type = "Interface"
#   private_dns_enabled = true
#   service_name = "com.amazonaws.ap-northeast-2.ssmmessages"
#   security_group_ids = [aws_security_group.ssm_ep_sg.id]
#   # subnet_ids = [aws_subnet.pri_sub_az1.id]
#   tags = {
#     Name = "yjs-ep-ssm-ssmmessage"
#   }
# }
# resource "aws_vpc_endpoint" "ep_ssm_ec2message" {
#   vpc_id       = aws_vpc.vpc.id
#   vpc_endpoint_type = "Interface"
#   private_dns_enabled = true
#   service_name = "com.amazonaws.ap-northeast-2.ec2messages"
#   security_group_ids = [aws_security_group.ssm_ep_sg.id]
#   # subnet_ids = [aws_subnet.pri_sub_az1.id]
#   tags = {
#     Name = "yjs-ep-ssm-ec2message"
#   }
# }
#
# resource "aws_vpc_endpoint_subnet_association" "esa_ssm_ssm" {
#   vpc_endpoint_id = aws_vpc_endpoint.ep_ssm_ssm.id
#   subnet_id       = aws_subnet.pri_sub_az1.id
# }
#
# resource "aws_vpc_endpoint_subnet_association" "esa_ssm_ssmmessage" {
#   vpc_endpoint_id = aws_vpc_endpoint.ep_ssm_ssmmessage.id
#   subnet_id       = aws_subnet.pri_sub_az1.id
# }
#
# resource "aws_vpc_endpoint_subnet_association" "esa_ssm_ec2message" {
#   vpc_endpoint_id = aws_vpc_endpoint.ep_ssm_ec2message.id
#   subnet_id       = aws_subnet.pri_sub_az1.id
# }
#
# # Bastion
# resource "aws_instance" "bastion" {
#   ami           = "ami-0897f20d7e803af8f"
#   instance_type = "t3.medium"
#   subnet_id = aws_subnet.pri_sub_az1.id
#   iam_instance_profile = aws_iam_instance_profile.ec2_profile.id
#   vpc_security_group_ids = [aws_security_group.ec2_sg.id]
#   associate_public_ip_address = "false"
#
#   tags = {
#     Name = "yjs-bastion"
#   }
# }