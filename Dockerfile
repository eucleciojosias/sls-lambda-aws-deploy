FROM atlassian/default-image:4

ARG S3_BUCKET
ARG AWS_EXECUTION_ROLE_ARN
ARG AWS_REGION
ARG SUBNET_IDS
ARG SECURITY_GROUP_IDS

ENV S3_BUCKET=$S3_BUCKET
ENV AWS_EXECUTION_ROLE_ARN=$AWS_EXECUTION_ROLE_ARN
ENV AWS_REGION=$AWS_REGION
ENV SUBNET_IDS=$SUBNET_IDS
ENV SECURITY_GROUP_IDS=$SECURITY_GROUP_IDS

RUN curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
RUN unzip awscliv2.zip
RUN ./aws/install
RUN rm -rf awscliv2.zip

RUN add-apt-repository ppa:rmescandon/yq
RUN apt update
RUN apt install yq -y
RUN npm install -g serverless

WORKDIR /

COPY ./entrypoint.sh ./run-sls.sh ./get-bitbucket-token.sh ./get-pr-data.sh /
COPY ./template.yaml /

ENTRYPOINT ["/entrypoint.sh"]
