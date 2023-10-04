#!/usr/bin/env bash

curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install

add-apt-repository ppa:rmescandon/yq
apt update
apt install yq -y
npm install -g serverless
