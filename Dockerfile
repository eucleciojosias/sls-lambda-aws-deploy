FROM mcr.microsoft.com/dotnet/sdk:7.0

RUN apt update -y
RUN apt install nodejs npm unzip -y
RUN npm install -g serverless
RUN dotnet tool install -g Amazon.Lambda.Tools
ENV PATH="${PATH}:~/.dotnet/tools"

RUN curl -s "https://awscli.amazonaws.com/awscli-exe-linux-aarch64.zip" -o "awscliv2.zip"
RUN unzip awscliv2.zip
RUN ./aws/install
RUN rm -rf awscliv2.zip

WORKDIR /app

COPY ./serverless.sh /
COPY ./serverless.yaml /

ENTRYPOINT ["/serverless.sh"]
