resource "aws_security_group" "app" {
  name        = "url-shortener-sg"
  description = "Firewall for k3s server"
  vpc_id      = aws_vpc.main.id
}

# SSH only from my IP
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.app.id
  description       = "SSH from my IP"
  cidr_ipv4         = var.my_ip
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

# HTTP: from everywhere (the app, through k3s' Traefik)
resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.app.id
  description       = "HTTP from anywhere"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

# Kubernetes API: only from my IP
resource "aws_vpc_security_group_ingress_rule" "k8s_api" {
  security_group_id = aws_security_group.app.id
  description       = "Kubernetes API from my IP"
  cidr_ipv4         = var.my_ip
  ip_protocol       = "tcp"
  from_port         = 6443
  to_port           = 6443
}

# Outgoing: everything allowed
resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.app.id
  description       = "All outbound trafic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}