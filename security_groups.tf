#ALB用セキュリティグループ
resource "aws_security_group" "alb" {
  name        = "terraform-alb-sg"
  description = "Security group for ALB"
  vpc_id      = aws_vpc.main.id
}

#インバウンドルール(https接続用)
resource "aws_vpc_security_group_ingress_rule" "in_alb" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}

#アウトバウンドルール（全開放）
resource "aws_vpc_security_group_egress_rule" "out_alb" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

#EC2用セキュリティグループ
resource "aws_security_group" "ec2" {
  name        = "terraform-ec2-sg"
  description = "Security group for EC2"
  vpc_id      = aws_vpc.main.id
}

#インバウンドルール（http接続用）
resource "aws_vpc_security_group_ingress_rule" "in_ec2" {
  security_group_id            = aws_security_group.ec2.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 80
  ip_protocol                  = "tcp"
  to_port                      = 80
}
#アウトバウンドルール（全開放）
resource "aws_vpc_security_group_egress_rule" "out_ec2" {
  security_group_id = aws_security_group.ec2.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

#RDS用セキュリティグループ
resource "aws_security_group" "rds" {
  name        = "terraform-rds-sg"
  description = "Security group for RDS"
  vpc_id      = aws_vpc.main.id
}

#インバウンドルール（mysql接続用）
resource "aws_vpc_security_group_ingress_rule" "in_rds" {
  security_group_id            = aws_security_group.rds.id
  referenced_security_group_id = aws_security_group.ec2.id
  from_port                    = 3306
  ip_protocol                  = "tcp"
  to_port                      = 3306
}

#アウトバウンドルール（全開放）
resource "aws_vpc_security_group_egress_rule" "out_rds" {
  security_group_id = aws_security_group.rds.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}