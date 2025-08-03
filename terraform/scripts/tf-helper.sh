#!/bin/bash
# Terraform Helper Script

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TERRAFORM_DIR="$(dirname "$SCRIPT_DIR")"

usage() {
    echo "Usage: $0 [init|plan|apply|destroy|validate|format] [environment]"
    echo "Environments: dev, staging, prod"
    exit 1
}

if [ $# -lt 1 ]; then
    usage
fi

COMMAND=$1
ENVIRONMENT=${2:-dev}
ENV_DIR="$TERRAFORM_DIR/environments/$ENVIRONMENT"

if [ ! -d "$ENV_DIR" ]; then
    echo "Environment directory not found: $ENV_DIR"
    exit 1
fi

cd "$TERRAFORM_DIR"

case $COMMAND in
    init)
        terraform init
        ;;
    plan)
        terraform plan -var-file="$ENV_DIR/terraform.tfvars"
        ;;
    apply)
        terraform apply -var-file="$ENV_DIR/terraform.tfvars"
        ;;
    destroy)
        terraform destroy -var-file="$ENV_DIR/terraform.tfvars"
        ;;
    validate)
        terraform validate
        ;;
    format)
        terraform fmt -recursive
        ;;
    *)
        usage
        ;;
esac
