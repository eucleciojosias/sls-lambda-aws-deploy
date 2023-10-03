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

params_list=""
build_params() {
  params=$(env | awk -F = '/^PARAM_/ {print $1}')
  for data in ${params}
  do
    # Remove prefix
    var_name=$(echo $data | sed 's/'^PARAM_'//g')
    params_list="$params_list --param $var_name=\"\${$data}\""
  done
}

STAGE=${STAGE:-$BITBUCKET_BRANCH}
if [[ ! -z "$BITBUCKET_PR_ID" ]]; then
  STAGE=$BITBUCKET_PR_ID
fi

# Required parameters
SERVERLESS_FILE=${SERVERLESS_FILE:?'SERVERLESS_FILE environment variable missing.'}

# Merge template and app yml files
cp "$SERVERLESS_FILE" .
yq eval-all '. as $item ireduce ({}; . * $item )' "$SERVERLESS_FILE" /template.yaml > /tmp/a.yaml

# Add prefix `sls-` to service name
yq e -i '.service |= "sls-" + .' /tmp/a.yaml

# Force log retention value
yq e '(.functions[]) .logRetentionInDays |= 7' /tmp/a.yaml > ./serverless.yaml

echo "Final serverless.yaml:"
echo "=============================================="
cat ./serverless.yaml
echo "=============================================="

build_params

sls_cmd=" \
  serverless deploy \
  --verbose \
  --stage $STAGE \
  --param serverlessFilePath=$SERVERLESS_FILE
  $params_list
"
echo "=============================================="
printf "${sls_cmd//--/\\n    --}\n"
echo "=============================================="

bash -c "$sls_cmd"
