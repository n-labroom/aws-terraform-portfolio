#最新版のAmazonLinux2のAMI情報
data "aws_ami" "example_ami" {
  most_recent = true #最新版を指定
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}


#EC2インスタンス
resource "aws_instance" "ec2_a" {
  ami                    = data.aws_ami.example_ami.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private_a1.id
  vpc_security_group_ids = [aws_security_group.ec2.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name
  user_data              = file("${path.module}/user_data.sh")
  tags = {
    Name = "terraform_ec2_a"
  }
}
resource "aws_instance" "ec2_c" {
  ami                    = data.aws_ami.example_ami.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private_c1.id
  vpc_security_group_ids = [aws_security_group.ec2.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name
  user_data              = file("${path.module}/user_data.sh")
  tags = {
    Name = "terraform_ec2_c"
  }
}
