# Cria a rede isolada para este ambiente.
resource "aws_vpc" "vpc" {
  cidr_block           = var.cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name      = var.name
    terraform = "true"
  }
}

# Gerencia o security group ou regra "aws_default_security_group" que controla o tráfego permitido.
resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.vpc.id
  # O SG padrão é fechado deliberadamente: regras necessárias devem ser explícitas nos SGs dos recursos.
  ingress = []
  egress  = []

  tags = {
    Name      = "${var.name}-default"
    terraform = "true"
  }
}

# Cria as subnets públicas, quando o ambiente tiver alguma.
resource "aws_subnet" "public_subnet" {
  count                   = length(var.public_subnets_cidr)
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = var.public_subnets_cidr[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = merge(
    {
      Name                     = "${var.name}-public-${count.index + 1}"
      terraform                = "true"
      "kubernetes.io/role/elb" = "1"
    },
    var.cluster_name != "" ? { "kubernetes.io/cluster/${var.cluster_name}" = "shared" } : {}
  )
}

# Cria as subnets privadas usadas pelos workloads.
resource "aws_subnet" "private_subnet" {
  count                   = length(var.private_subnets_cidr)
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = var.private_subnets_cidr[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = merge(
    {
      Name                              = "${var.name}-private-${count.index + 1}"
      terraform                         = "true"
      "kubernetes.io/role/internal-elb" = "1"
    },
    var.cluster_name != "" ? { "kubernetes.io/cluster/${var.cluster_name}" = "shared" } : {}
  )
}

# As subnets públicas dos spokes oferecem saída direta pela Internet para ALBs voltados à Internet.
# A saída dos nós dos clusters continua pelas subnets privadas e pelo Transit Gateway do hub.
resource "aws_internet_gateway" "spoke" {
  count  = var.cluster_name != "" && length(var.public_subnets_cidr) > 0 ? 1 : 0
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name      = "${var.name}-igw"
    terraform = "true"
  }
}

# Gerencia a rota/recurso de roteamento "aws_route_table" usado para direcionar tráfego entre redes.
resource "aws_route_table" "public" {
  count  = var.cluster_name != "" && length(var.public_subnets_cidr) > 0 ? 1 : 0
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name      = "${var.name}-public"
    terraform = "true"
  }
}

# Gerencia a rota/recurso de roteamento "aws_route" usado para direcionar tráfego entre redes.
resource "aws_route" "public_internet" {
  count                  = var.cluster_name != "" && length(var.public_subnets_cidr) > 0 ? 1 : 0
  route_table_id         = aws_route_table.public[0].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.spoke[0].id
}

# Gerencia a rota/recurso de roteamento "aws_route_table_association" usado para direcionar tráfego entre redes.
resource "aws_route_table_association" "public" {
  count          = var.cluster_name != "" ? length(var.public_subnets_cidr) : 0
  subnet_id      = aws_subnet.public_subnet[count.index].id
  route_table_id = aws_route_table.public[0].id
}

# Cria subnets dedicadas ao attachment do Transit Gateway na VPC hub.
resource "aws_subnet" "transit_subnet" {
  count                   = length(var.transit_subnets_cidr)
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = var.transit_subnets_cidr[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name      = "${var.name}-transit-${count.index + 1}"
    terraform = "true"
  }
}
