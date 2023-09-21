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
SERVICE_ID=${SERVICE_ID:?'SERVICE_ID environment variable missing.'}
FUNCTION_PATH=${FUNCTION_PATH:?'FUNCTION_PATH environment variable missing.'}
HANDLER=${HANDLER:?'HANDLER environment variable missing.'}


# ===============================
echo "Building dotnet project on $FUNCTION_PATH"
cd "$FUNCTION_PATH"

aws_wes_access_key_id=$AWS_ACCESS_KEY_ID
aws_wes_secret_access_key=$AWS_SECRET_ACCESS_KEY
export AWS_ACCESS_KEY_ID=$AWS_Acme_ACCESS_KEY_ID
export AWS_SECRET_ACCESS_KEY=$AWS_Acme_SECRET_ACCESS_KEY

aws codeartifact login --tool dotnet --repository acme-nextgen-nuget \
  --domain acme --domain-owner "$AWS_ACCOUNT_ID" --region "$AWS_REGION"

export AWS_ACCESS_KEY_ID=$aws_wes_access_key_id
export AWS_SECRET_ACCESS_KEY=$aws_wes_secret_access_key

echo "=============================================="
cat /serverless.yaml | sed "s/{SERVICE_NAME}/$SERVICE_ID/g" > ./serverless.yaml

build_env_json

echo "Final serverless.yaml:"
echo "=============================================="
cat ./serverless.yaml
echo "=============================================="
echo "env.json"
cat ./env.json

echo "=============================================="
dotnet lambda package --output-package bin/Release/net7.0/lambda.zip
sls_cmd=" \
  serverless deploy  \
  --verbose          \
  --param handler=$HANDLER \
  --stage $STAGE
"

echo "$sls_cmd"
bash -c "$sls_cmd"
