FROM mcr.microsoft.com/dotnet/sdk:7.0

ARG AWS_ACCESS_KEY_ID
ARG AWS_SECRET_ACCESS_KEY

ENV AWS_ACCESS_KEY_ID=$AWS_ACCESS_KEY_ID
ENV AWS_SECRET_ACCESS_KEY=$AWS_SECRET_ACCESS_KEY

RUN apt update -y
RUN curl -sL https://deb.nodesource.com/setup_16.x | bash -
RUN apt-get install -y nodejs
RUN apt install npm zip unzip -y
RUN npm install -g serverless
RUN dotnet tool install -g Amazon.Lambda.Tools
ENV PATH="${PATH}:~/.dotnet/tools"

RUN curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
RUN unzip awscliv2.zip
RUN ./aws/install
RUN rm -rf awscliv2.zip

WORKDIR /

COPY ./*.sh /
COPY ./serverless.yaml /

ENTRYPOINT ["/entrypoint.sh"]
