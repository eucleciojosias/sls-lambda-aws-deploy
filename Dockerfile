FROM atlassian/default-image:4

ARG S3_BUCKET
ARG AWS_EXECUTION_ROLE_ARN

ARG AWS_ACCESS_KEY_ID
ARG AWS_SECRET_ACCESS_KEY
ARG AWS_REGION

ENV S3_BUCKET=$S3_BUCKET
ENV AWS_EXECUTION_ROLE_ARN=$AWS_EXECUTION_ROLE_ARN

ENV AWS_ACCESS_KEY_ID=$AWS_ACCESS_KEY_ID
ENV AWS_SECRET_ACCESS_KEY=$AWS_SECRET_ACCESS_KEY
ENV AWS_REGION=$AWS_REGION

RUN curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
RUN unzip awscliv2.zip
RUN ./aws/install
RUN rm -rf awscliv2.zip

RUN add-apt-repository ppa:rmescandon/yq
RUN apt update
RUN apt install yq -y
RUN npm install -g serverless

WORKDIR /

COPY ./entrypoint.sh /
COPY ./template.yaml /

ENTRYPOINT ["/entrypoint.sh"]
