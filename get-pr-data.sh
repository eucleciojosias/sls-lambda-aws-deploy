#!/usr/bin/env bash

# Bitbucket API
host=https://api.bitbucket.org/2.0
workspace=${BITBUCKET_WORKSPACE:?"BITBUCKET_WORKSPACE environment variable missing."}

access_token=${1:?"The first param \`access_token\` is missing"}
repo_slug=${2:?"The first param \`repo_slug\` is missing"}
pr_id=${3:?"The second param \`pr_id\` is missing"}

url="$host/repositories/$workspace/$repo_slug/pullrequests/$pr_id?fields=state,source.branch,source.commit.hash"
response=$(curl -s "$url" \
    -H "Authorization: Bearer $access_token" \
    -H "Content-Type: application/json")

echo "$response"
