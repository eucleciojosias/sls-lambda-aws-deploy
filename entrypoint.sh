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
SERVERLESS_FILE=${SERVERLESS_FILE:?'SERVERLESS_FILE environment variable missing.'}

# Merge template and app yml files
cp "$SERVERLESS_FILE" .
yq eval-all '. as $item ireduce ({}; . * $item )' "$SERVERLESS_FILE" /template.yaml > /tmp/a.yaml

# Add prefix `sls-` to service name
yq e -i '.service |= "sls-" + .' /tmp/a.yaml

# Force log retention value
# yq e '(.functions[]) .logRetentionInDays |= 7' /tmp/a.yaml > ./serverless.yaml

cat /tmp/a.yaml > ./serverless.yaml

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
