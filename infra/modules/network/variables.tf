# Declara a entrada "vpc_id" usada para parametrizar este root ou módulo.
variable "vpc_id" {
  type = string
}

# Declara a entrada "public_subnet_ids" usada para parametrizar este root ou módulo.
variable "public_subnet_ids" {
  type = list(string)
}

# Declara a entrada "transit_subnet_ids" usada para parametrizar este root ou módulo.
variable "transit_subnet_ids" {
  type = list(string)
}

# Declara a entrada "target_vpc_cidr_blocks" usada para parametrizar este root ou módulo.
variable "target_vpc_cidr_blocks" {
  type = list(string)
}

# Declara a entrada "target_group_cluster_names" usada para parametrizar este root ou módulo.
variable "target_group_cluster_names" {
  type = map(string)
}
