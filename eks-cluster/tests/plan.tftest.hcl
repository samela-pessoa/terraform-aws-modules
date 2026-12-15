mock_provider "aws" {}

run "entrada_minima_e_completa" {
  command = plan

  assert {
    condition     = length(output.eks_cluster_arns) == 2
    error_message = "Esperadas duas entradas."
  }
}
