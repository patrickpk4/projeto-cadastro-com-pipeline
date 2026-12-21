# Expõe o valor calculado "transit_gateway_id" para consumo por outro root, módulo ou pipeline.
output "transit_gateway_id" {
  value = aws_ec2_transit_gateway.central_egress.id
}

# Expõe o valor calculado "hub_attachment_id" para consumo por outro root, módulo ou pipeline.
output "hub_attachment_id" {
  value = aws_ec2_transit_gateway_vpc_attachment.hub.id
}

# Expõe o valor calculado "hub_route_table_id" para consumo por outro root, módulo ou pipeline.
output "hub_route_table_id" {
  value = aws_ec2_transit_gateway_route_table.hub.id
}
