FROM ubuntu:24.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    git build-essential autoconf automake libtool pkg-config \
    libestr-dev libfastjson-dev librelp-dev libssl-dev \
    zlib1g-dev libnet1-dev uuid-dev \
    libgcrypt20-dev libgpg-error-dev \
    libcurl4-openssl-dev \
    libsystemd-dev \
    flex bison python3-docutils \
    ca-certificates wget && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

WORKDIR /tmp
RUN git clone --depth 1 https://github.com/rsyslog/rsyslog.git

WORKDIR /tmp/rsyslog
RUN ./autogen.sh && \
    ./configure --enable-omudpspoof --enable-imjournal --prefix=/usr && \
    make -j"$(nproc)" && make install


FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    libestr0 libfastjson4 librelp0 libssl3 zlib1g uuid-runtime \
    libgcrypt20 libgpg-error0 libcurl4 ca-certificates libnet1 && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr /usr
COPY --from=builder /lib /lib

RUN mkdir -p /etc/rsyslog.d /var/log/remote /var/lib/rsyslog

EXPOSE 514/tcp 514/udp
CMD ["/usr/sbin/rsyslogd", "-n"]
