ARG BASE_TAG="1.16.0"
FROM kasmweb/ubuntu-focal-desktop:$BASE_TAG

USER root

ENV HOME=/home/kasm-default-profile
ENV STARTUPDIR=/dockerstartup
WORKDIR $HOME

######### Customize Container Here ###########
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y \
      openconnect \
      vpnc-scripts \
      iproute2 \
      iptables \
      dnsutils \
      ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Startup script that will run openconnect
COPY openconnect_start.sh /dockerstartup/openconnect_start.sh
RUN chmod +x /dockerstartup/openconnect_start.sh
######### End Customizations ###########

RUN chown 1000:0 $HOME
RUN $STARTUPDIR/set_user_permission.sh $HOME

ENV HOME=/home/kasm-user
WORKDIR $HOME
RUN mkdir -p $HOME && chown -R 1000:0 $HOME
USER 1000
