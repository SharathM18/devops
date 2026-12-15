#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="$1"
IMAGE_TAG="$2"

echo "Deploying environment=${ENVIRONMENT} with image tag=${IMAGE_TAG}"
# Plug in your target trigger here:
# - AWS EC2 (SSM): aws ssm send-command --document-name "AWS-RunShellScript" --targets "Key=tag:Env,Values=${ENVIRONMENT}" --parameters "commands=['export TAG=${IMAGE_TAG} && docker compose -f /opt/xyz/docker-compose.yml pull && docker compose -f /opt/xyz/docker-compose.yml up -d']"
# - SSH VM: ssh deploy@"$DEPLOY_HOST" "IMAGE_TAG=${IMAGE_TAG} docker compose -f /opt/xyz/docker-compose.yml up -d"
