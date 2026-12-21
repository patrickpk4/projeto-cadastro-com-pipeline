# Cria a policy IAM com as permissões oficiais necessárias ao AWS Load Balancer Controller.
resource "aws_iam_policy" "alb_controller" {
  name   = "alb-controller-${var.cluster_name}"
  policy = file("${path.module}/iam_policy.json")
}

# Permite que o serviço de pods do EKS assuma a role por meio do agente Pod Identity.
data "aws_iam_policy_document" "alb_controller_trust" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

# Cria a role IAM que será associada ao ServiceAccount do controller no cluster.
resource "aws_iam_role" "alb_controller" {
  name               = "alb-controller-${var.cluster_name}"
  assume_role_policy = data.aws_iam_policy_document.alb_controller_trust.json
}

# Anexa à role do controller a policy com permissões sobre ELB, EC2 e recursos relacionados.
resource "aws_iam_role_policy_attachment" "alb_controller" {
  role       = aws_iam_role.alb_controller.name
  policy_arn = aws_iam_policy.alb_controller.arn
}

# Instala o addon do agente Pod Identity no cluster para entregar credenciais IAM aos pods.
resource "aws_eks_addon" "pod_identity" {
  cluster_name = module.eks[0].cluster_name
  addon_name   = "eks-pod-identity-agent"
}

# Associa o ServiceAccount aws-load-balancer-controller à role IAM criada neste arquivo.
resource "aws_eks_pod_identity_association" "alb_controller" {
  cluster_name    = module.eks[0].cluster_name
  namespace       = "kube-system"
  service_account = "aws-load-balancer-controller"
  role_arn        = aws_iam_role.alb_controller.arn

  depends_on = [aws_eks_addon.pod_identity]
}
