#!/usr/bin/env bash

curl -sX POST -u "$BITBUCKET_CLIENT_ID:$BITBUCKET_SECRET" \
    "https://bitbucket.org/site/oauth2/access_token" \
    -d grant_type=client_credentials -d scopes=pullrequest | jq -r .access_token
