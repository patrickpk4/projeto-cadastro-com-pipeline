# Configura o provider AWS, a região e as tags padrão aplicadas aos recursos criados neste root.
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = "hub"
      Owner       = var.owner
      Stack       = "hub"
      Terraform   = "true"
    }
  }
}
