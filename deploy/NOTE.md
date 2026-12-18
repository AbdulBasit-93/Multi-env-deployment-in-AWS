You do NOT need to clone the repo or run setup-vm.sh on the VMs.
The pipeline's `actions/checkout` brings the code, and deploy/deploy.sh
bootstraps the VM on its first run. The ONLY manual per-VM step is
installing the GitHub self-hosted agent (runner) with the right label.
