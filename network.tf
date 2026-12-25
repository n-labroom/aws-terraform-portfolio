#VPCの作成
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "portfolio-vpc"
  }

}

# パブリックサブネット（public-subnet-a）作成
resource "aws_subnet" "public_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "ap-northeast-1a"

  tags = {
    Name = "public-subnet-a"
  }

}

# パブリックサブネット(public-subnet-c)作成
resource "aws_subnet" "public_c" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "ap-northeast-1c"

  tags = {
    Name = "public-subnet-c"
  }

}

#プライベートサブネット(private-subnet-a1)作成
resource "aws_subnet" "private_a1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = "ap-northeast-1a"

  tags = {
    Name = "private-subnet-a1"
  }

}

#プライベートサブネット(private-subnet-a2)作成
resource "aws_subnet" "private_a2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.21.0/24"
  availability_zone = "ap-northeast-1a"

  tags = {
    Name = "private-subnet-a2"
  }

}

#プライベートサブネット(private_subunet_c1)作成
resource "aws_subnet" "private_c1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.12.0/24"
  availability_zone = "ap-northeast-1c"

  tags = {
    Name = "private-subnet-c1"
  }

}

#プライベートサブネット(private_subnet_c2)作成
resource "aws_subnet" "private_c2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.22.0/24"
  availability_zone = "ap-northeast-1c"

  tags = {
    Name = "private-subunet-c2"
  }

}

#インターネットゲートウェイ作成
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "terraform-igw"
  }
}

#Elastic IP作成
resource "aws_eip" "eip-a" {
  domain     = "vpc"
  depends_on = [aws_internet_gateway.igw]

  tags = {
    Name = "eip-1a"
  }
}

resource "aws_eip" "eip-c" {
  domain     = "vpc"
  depends_on = [aws_internet_gateway.igw]

  tags = {
    Name = "eip-1c"
  }

}
#NAT Gateway作成(各EIPと関連付け)
resource "aws_nat_gateway" "ngw-a" {
  allocation_id = aws_eip.eip-a.id
  subnet_id     = aws_subnet.public_a.id
  depends_on    = [aws_eip.eip-a]

  tags = {
    Name = "terraform-ngw-a"
  }

}

resource "aws_nat_gateway" "ngw-c" {
  allocation_id = aws_eip.eip-c.id
  subnet_id     = aws_subnet.public_c.id
  depends_on    = [aws_eip.eip-c]
  tags = {
    Name = "terraform-ngw-c"
  }

}

#パブリックルートテーブル作成(１つのルートテーブルに各パブリックサブネットを関連付け)
resource "aws_route_table" "route_table_public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "terraform-public-rt"
  }

}

resource "aws_route_table_association" "route_table_associatoin_public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.route_table_public.id
}

resource "aws_route_table_association" "route_table_associstion_public_c" {
  subnet_id      = aws_subnet.public_c.id
  route_table_id = aws_route_table.route_table_public.id
}

#プライベートルートテーブル作成(2つのルートテーブルに各プライベートサブネットを関連付け)

resource "aws_route_table" "route_table_private_a" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.ngw-a.id
  }
  tags = {
    Name = "terraform_private_rt_a"
  }
}

resource "aws_route_table_association" "route_table_association_private_a" {
  subnet_id      = aws_subnet.private_a1.id
  route_table_id = aws_route_table.route_table_private_a.id
}


resource "aws_route_table" "route_table_private_c" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.ngw-c.id
  }
  tags = {
    Name = "terraform_private_rt_c"
  }
}
resource "aws_route_table_association" "route_table_association_private_c" {
  subnet_id      = aws_subnet.private_c1.id
  route_table_id = aws_route_table.route_table_private_c.id
}

