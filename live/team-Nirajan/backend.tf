terraform {
  # State lives outside the runner workspace: actions/checkout runs
  # `git clean -ffdx`, which deleted the old in-repo terraform.tfstate on every run.
  backend "local" {
    path = "/home/nirajan/tfstate/team-Nirajan/terraform.tfstate"
  }
}
