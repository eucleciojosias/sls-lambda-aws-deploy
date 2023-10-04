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
ACTION=${ACTION:-'deploy'}

# Merge template and app yml files
cp "$SERVERLESS_FILE" .
./run-sls.sh "$stage" "$ACTION" "$params_list"
