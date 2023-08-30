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

# REQUIRED PARAMETERS
FUNCTION_PATH=${FUNCTION_PATH:?'FUNCTION_PATH environment variable missing.'}
LANGUAGE=${LANGUAGE:?'LANGUAGE environment variable missing.'}

# EXECUTION
cd "$FUNCTION_PATH"

if [[ "$LANGUAGE" == "dotnet" ]]; then
  echo "Building dotnet project..."

  aws codeartifact login --tool dotnet --repository acme-nextgen-nuget \
    --domain acme --domain-owner "$AWS_ACCOUNT_ID" --region "$AWS_REGION"
  aws codeartifact login --tool dotnet --repository acme-nextgen-nuget \
    --domain acme --domain-owner 123456789012 --region us-east-1

  dotnet lambda package --output-package bin/Release/net7.0/lambda.zip
  ls -l bin/Release/net7.0/
else
  echo "$LANGUAGE is not supported."
  exit 1
fi

bash -c " \
  serverless deploy  \
  --verbose          \
  --stage $STAGE
"
