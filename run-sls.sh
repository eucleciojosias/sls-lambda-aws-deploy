#!/usr/bin/env bash

stage=${1:?"The param stage is missing"}
action=${2:?"The param action is missing"}
serverless_file_path=${3:?"The param serverless file path is missing"}

# Merge template and app yml files
yq eval-all '. as $item ireduce ({}; . * $item )' "$serverless_file_path" /template.yaml > /tmp/a.yaml
# Add prefix `sls-` to service name
yq e -i '.service |= "sls-" + .' /tmp/a.yaml
# Force log retention value
yq e '(.functions[]) .logRetentionInDays |= 7' /tmp/a.yaml > ./serverless.yaml

echo "Final serverless.yaml:"
echo "================================================"
cat ./serverless.yaml
echo "================================================"

sls_cmd="serverless $action --verbose --debug --stage $stage"
echo "================================================"
printf "${sls_cmd//--/\\n    --}\n"
echo "================================================"
# bash -c "$sls_cmd"