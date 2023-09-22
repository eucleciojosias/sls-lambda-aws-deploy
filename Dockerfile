FROM mcr.microsoft.com/dotnet/sdk:7.0

ARG S3_BUCKET
ARG AWS_ACCESS_KEY_ID
ARG AWS_SECRET_ACCESS_KEY
ARG AWS_WES_ACCESS_KEY_ID
ARG AWS_WES_SECRET_ACCESS_KEY

ENV S3_BUCKET=$S3_BUCKET
ENV AWS_ACCESS_KEY_ID=$AWS_ACCESS_KEY_ID
ENV AWS_SECRET_ACCESS_KEY=$AWS_SECRET_ACCESS_KEY
ENV AWS_WES_ACCESS_KEY_ID=$AWS_WES_ACCESS_KEY_ID
ENV AWS_WES_SECRET_ACCESS_KEY=$AWS_WES_SECRET_ACCESS_KEY

RUN apt update -y
RUN apt install apt-utils zip unzip jq -y
RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.5/install.sh | bash
RUN source ~/.bashrc && nvm install v20.7.0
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
