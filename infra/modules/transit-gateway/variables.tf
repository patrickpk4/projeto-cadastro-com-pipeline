# Declara a entrada "hub_vpc_id" usada para parametrizar este root ou módulo.
variable "hub_vpc_id" {
  type = string
}

# Declara a entrada "hub_transit_subnet_ids" usada para parametrizar este root ou módulo.
variable "hub_transit_subnet_ids" {
  type = list(string)
}
