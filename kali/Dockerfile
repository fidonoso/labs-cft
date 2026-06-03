FROM kalilinux/kali-rolling:latest

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    iputils-ping \
    net-tools \
    curl \
    wget \
    nmap \
    hydra \
    gobuster \
    metasploit-framework \
    sqlmap \
    john \
    proxychains4 \
    netcat-traditional \
    ftp \
    smbclient \
    mariadb-client \
    openssh-client \
    python3 \
    python3-pip \
    wordlists \
    dirb \
    dirbuster \
    && gunzip /usr/share/wordlists/rockyou.txt.gz || true \
    && ln -sf /usr/share/dirb/wordlists /usr/share/wordlists/dirb \
    && ln -sf /usr/share/dirbuster/wordlists /usr/share/wordlists/dirbuster \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

COPY proxychains4.conf /etc/proxychains4.conf

WORKDIR /root/auditoria

CMD ["/bin/bash"]
