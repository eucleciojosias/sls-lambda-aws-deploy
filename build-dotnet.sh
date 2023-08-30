#!/usr/bin/env bash

# EXECUTION
echo "Building dotnet project..."

aws codeartifact login --tool dotnet --repository acme-nextgen-nuget --domain acme --domain-owner "$AWS_ACCOUNT_ID" --region "$AWS_DEFAULT_REGION"

dotnet lambda package --output-package bin/Release/net7.0/lambda.zip
ls -l bin/Release/net7.0/
