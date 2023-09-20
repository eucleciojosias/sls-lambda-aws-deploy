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

STAGE=${STAGE:-$BITBUCKET_BRANCH}

# Required parameters
FUNCTION_PATH=${FUNCTION_PATH:?'FUNCTION_PATH environment variable missing.'}
HANDLER=${HANDLER:?'HANDLER environment variable missing.'}


# ===============================
echo "Building dotnet project on $FUNCTION_PATH"
cd "$FUNCTION_PATH"

aws codeartifact login --tool dotnet --repository acme-nextgen-nuget \
  --domain acme --domain-owner "$AWS_ACCOUNT_ID" --region "$AWS_REGION"

echo "=============================================="
functionName=$(echo ${HANDLER%::*})
functionName=$(echo ${functionName#*::} | sed 's/\.//g')
serviceName="${BITBUCKET_REPO_SLUG}-${functionName}"
cat /serverless.yaml | sed "s/{SERVICE_NAME}/$serviceName/g" > ./serverless.yaml

echo "Final serverless.yaml:"
echo "=============================================="
cat ./serverless.yaml
echo "=============================================="

echo "=============================================="
dotnet lambda package --output-package bin/Release/net7.0/lambda.zip
sls_cmd=" \
  serverless deploy  \
  --verbose          \
  --param handler=$HANDLER \
  --stage $STAGE
"
# serverless deploy --verbose --param handler=bootstrap::Acme.Cognito.Admin.Migration.Function::FunctionHandler --stage deployment


echo "$sls_cmd"
bash -c "$sls_cmd"
