FROM mcr.microsoft.com/dotnet/sdk:7.0

ARG S3_BUCKET
ARG AWS_ACCESS_KEY_ID
ARG AWS_SECRET_ACCESS_KEY
ARG AWS_Acme_ACCESS_KEY_ID
ARG AWS_Acme_SECRET_ACCESS_KEY

ENV S3_BUCKET=$S3_BUCKET
ENV AWS_ACCESS_KEY_ID=$AWS_ACCESS_KEY_ID
ENV AWS_SECRET_ACCESS_KEY=$AWS_SECRET_ACCESS_KEY
ENV AWS_Acme_ACCESS_KEY_ID=$AWS_Acme_ACCESS_KEY_ID
ENV AWS_Acme_SECRET_ACCESS_KEY=$AWS_Acme_SECRET_ACCESS_KEY

RUN apt update -y
RUN curl -sL https://deb.nodesource.com/setup_18.x | bash -
RUN apt install -y nodejs
RUN apt install zip unzip jq -y
RUN npm install -g serverless
RUN dotnet tool install -g Amazon.Lambda.Tools
ENV PATH="${PATH}:~/.dotnet/tools"

RUN curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
RUN unzip awscliv2.zip
RUN ./aws/install
RUN rm -rf awscliv2.zip

WORKDIR /

COPY ./entrypoint.sh /
COPY ./serverless.yml /

ENTRYPOINT ["/entrypoint.sh"]
