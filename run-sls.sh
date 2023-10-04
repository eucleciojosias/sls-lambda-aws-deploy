#!/usr/bin/env bash

stage=${1:?"The first param \`stage\` is missing"}
action=${2:?"The second param \`action\` is missing"}
params_list=${3:-""}
SERVERLESS_FILE=${SERVERLESS_FILE:-"/tmp/serverless.yaml"}

# Merge template and app yml files
yq eval-all '. as $item ireduce ({}; . * $item )' "$SERVERLESS_FILE" ./template.yaml > /tmp/a.yaml
# Add prefix `sls-` to service name
yq e -i '.service |= "sls-" + .' /tmp/a.yaml
# Force log retention value
yq e '(.functions[]) .logRetentionInDays |= 7' /tmp/a.yaml > ./serverless.yaml

echo "Final serverless.yaml:"
echo "================================================"
cat ./serverless.yaml
echo "================================================"

sls_cmd=" \
  serverless $action \
  --verbose \
  --debug \
  --stage $STAGE \
  --param serverlessFilePath=$SERVERLESS_FILE
  $params_list
"
echo "================================================"
printf "${sls_cmd//--/\\n    --}\n"
echo "================================================"
# bash -c "$sls_cmd"