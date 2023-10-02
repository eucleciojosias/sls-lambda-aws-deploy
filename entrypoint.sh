#!/usr/bin/env bash

set -e
printf "
  ____ ___ ____  _____    _    ____  __  __
 / ___|_ _|  _ \| ____|  / \  |  _ \|  \/  |
 \___ \| || | | |  _|   / _ \ | |_) | |\/| |
  ___) | || |_| | |___ / ___ \|  _ <| |  | |
 |____/___|____/|_____/_/   \_\_| \_\_|  |_|

"
enable_debug() {
  if [[ "${DEBUG}" == "true" ]]; then
    echo "Enabling debug mode."
    set -x
  fi
}
enable_debug

build_env_json() {
  env_json="{}"
  custom_values=$(env | awk -F = '/^ENV_/ {print $1}')
  for data in ${custom_values}
  do
    # Remove prefix
    var_name=$(echo $data | sed 's/'^ENV_'//g')
    var_value=$(bash -c "echo \${$data}")
    env_json=$(echo "$env_json" | jq --arg "$var_name" "$var_value" ". + {${var_name}: \$${var_name}}")
  done

  echo "$env_json" > ./env.json
}

STAGE=${STAGE:-$BITBUCKET_BRANCH}

# Required parameters
SERVERLESS_FILE=${SERVERLESS_FILE:?'SERVERLESS_FILE environment variable missing.'}

# Merge template and app yml files
cp "$SERVERLESS_FILE" .
yq eval-all '. as $item ireduce ({}; . * $item )' "$TEMPLATE_FILE" .template.yml > /tmp/a.yml

# Force log retention value
yq e '(.functions[]) .logRetentionInDays |= 7' /tmp/a.yml > ./serverless.yml

build_env_json
echo "env.json"
echo "=============================================="
cat ./env.json
echo "=============================================="

echo "Final serverless.yaml:"
echo "=============================================="
cat ./serverless.yaml
echo "=============================================="

sls_cmd=" \
  serverless deploy \
  --verbose \
  --stage $STAGE
"

echo "$sls_cmd"
bash -c "$sls_cmd"
