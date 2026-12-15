mock_provider "aws" {}

run "entrada_minima_e_completa" {
  command = plan

  assert {
    condition     = length(output.instance_ids) == 2
    error_message = "Esperadas duas entradas."
  }
}
