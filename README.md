# CI/CD on EC2 - QA -> Pre-prod -> Production (with approval)

A tiny Flask app that shows which environment it is running in.
One pipeline deploys it to three EC2 VMs in order, with a manual approval
before production.

## App
- `GET /`        -> shows "Environment: QA/PRE-PROD/PRODUCTION"
- `GET /health`  -> {"status":"ok","environment":"..."}

## Clone
    git clone https://github.com/<you>/cicd-ec2-lab.git

## Pipeline flow (.github/workflows/deploy.yml)
    test (GitHub runner, pytest)
      -> deploy-qa        (self-hosted runner, label: qa)
      -> deploy-preprod   (self-hosted runner, label: preprod)
      -> deploy-production(self-hosted runner, label: prod)  [waits for approval]

See the step-by-step guide shared with this repo.
