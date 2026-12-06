# Dockerfile generated using karavomarangos - https://git.windmaker.net/a-castellano/karavomarangos
ARG BASE_IMAGE=harbor.windmaker.net/limani/base
FROM $BASE_IMAGE

MAINTAINER Álvaro Castellano Vela <alvaro@windmaker.net>

COPY aptly/files/aptly.conf /tmp/aptly.conf
COPY aptly/files/run_aptly_serve_and_api.sh /usr/local/bin/run_aptly_serve_and_api.sh

RUN \
  apt-get update -qq && \
  apt-get install -qq -o=Dpkg::Use-Pty=0 -y gnupg ca-certificates wget --no-install-recommends && \
  gpg --keyserver keyserver.ubuntu.com --recv-keys EE727D4449467F0E && \
  gpg --export EE727D4449467F0E | gpg --dearmor > /etc/apt/keyrings/aptly.gpg && \
  echo "Types: deb " > /etc/apt/sources.list.d/aptly.sources && \
  echo "URIs: http://repo.aptly.info/release " >> /etc/apt/sources.list.d/aptly.sources && \
  echo "Suites: resolute " >> /etc/apt/sources.list.d/aptly.sources && \
  echo "Components: main " >> /etc/apt/sources.list.d/aptly.sources && \
  echo "Architectures: amd64 " >> /etc/apt/sources.list.d/aptly.sources && \
  echo "Signed-By: /etc/apt/keyrings/aptly.gpg" >> /etc/apt/sources.list.d/aptly.sources && \
  apt-get update -qq && \
  apt-get install -qq -o=Dpkg::Use-Pty=0 -y \
    aptly-api=1.6.3 \
    gnupg=2.4.8-4ubuntu3.1 \
    aptly=1.6.3 \
    ca-certificates=20261130ubuntu0.26.04.1 \
    --no-install-recommends && \
  apt-get purge -qq -o=Dpkg::Use-Pty=0 -y  wget  && \
  apt-get autoremove -qq -o=Dpkg::Use-Pty=0 -y && \
  apt-get autoclean -qq -o=Dpkg::Use-Pty=0 -y && \
  rm -rf /var/lib/apt/lists/* && \
  mv /tmp/aptly.conf /etc/aptly.conf && \
  chown root:aptly-api /etc/aptly.conf && \
  chmod 640 /etc/aptly.conf && \
  install -d -o aptly-api -g aptly-api -m 750 /var/lib/aptly && \
  chmod +x /usr/local/bin/run_aptly_serve_and_api.sh 

USER aptly-api
ENV APTLY_CONFIG=/etc/aptly.conf APTLY_SERVE_LISTEN=:8080 APTLY_API_LISTEN=:8081 APTLY_SERVE_RETRY_INTERVAL=10 
EXPOSE 8080 8081 
CMD ["/usr/local/bin/run_aptly_serve_and_api.sh"]