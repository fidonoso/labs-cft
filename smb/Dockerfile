FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y samba && \
    mkdir -p /srv/samba/compartido && \
    mkdir -p /srv/samba/confidencial && \
    useradd -M -s /usr/sbin/nologin empleado && \
    (echo empleado123; echo empleado123) | smbpasswd -a -s empleado && \
    chmod 777 /srv/samba/compartido && \
    chmod 750 /srv/samba/confidencial && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Archivos del share público (4 documentos realistas + flag)
COPY files/compartido/ /srv/samba/compartido/

# Archivos del share confidencial (nómina, accesos, contratos + flag)
COPY files/confidencial/ /srv/samba/confidencial/

COPY smb.conf /etc/samba/smb.conf

EXPOSE 445 139

CMD ["smbd", "--foreground", "--no-process-group"]
