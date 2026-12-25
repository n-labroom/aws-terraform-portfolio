#サブネットグループ
resource "aws_db_subnet_group" "default" {
  name       = "main"
  subnet_ids = [aws_subnet.private_a2.id, aws_subnet.private_c2.id]
}


#RDS MySQL
resource "aws_db_instance" "rds" {
  allocated_storage   = 20
  db_name             = "terraformdb"
  engine              = "mysql"
  engine_version      = "8.4.13"
  instance_class      = "db.t3.micro"
  username            = "admin"
  password            = var.db_password
  skip_final_snapshot = true

  db_subnet_group_name   = aws_db_subnet_group.default.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  multi_az               = true #マルチAZ
}