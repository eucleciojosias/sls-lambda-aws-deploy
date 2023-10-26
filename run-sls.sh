#!/usr/bin/env bash

stage=${1:?"The first param \`stage\` is missing"}
action=${2:?"The second param \`action\` is missing"}
params_list=${3:-""}
SERVERLESS_FILE=${SERVERLESS_FILE:-"/tmp/serverless.yaml"}
TEMPLATE_FILE=${TEMPLATE_FILE:-"/template.yaml"}

# Merge template and app yml files
yq eval-all '. as $item ireduce ({}; . * $item )' "$SERVERLESS_FILE" "$TEMPLATE_FILE" > /tmp/a.yaml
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
  --stage $stage \
  --param serverlessFilePath=$SERVERLESS_FILE \
  $params_list
"
printf "${sls_cmd//--/\\n    --}\n"

bash -c "$sls_cmd"
