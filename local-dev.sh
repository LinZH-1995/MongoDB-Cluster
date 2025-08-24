#!/bin/bash
DOCKER_YAML="docker-compose.yml"
if [ -f "./.env" ]; then
  DOCKER_ENV="./.env"
else
  DOCKER_ENV="./.env.example"
fi

chmod +x ./generate-tls-certificate.sh && ./generate-tls-certificate.sh --force
docker compose -f $DOCKER_YAML build && \
docker compose -f $DOCKER_YAML --env-file $DOCKER_ENV up -d
chmod +x ./shellscripts/init-mongodb-cluster.sh && ./shellscripts/init-mongodb-cluster.sh
