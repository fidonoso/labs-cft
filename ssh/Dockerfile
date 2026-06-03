FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y openssh-server sudo python3 && \
    mkdir /var/run/sshd && \
    # Usuario root con password débil
    echo 'root:toor' | chpasswd && \
    # Usuario administrador de sistemas
    useradd -m -s /bin/bash admin && \
    echo 'admin:admin123' | chpasswd && \
    # Usuario de RRHH
    useradd -m -s /bin/bash empleado && \
    echo 'empleado:empleado2024' | chpasswd && \
    # Habilitar login por password (incluyendo root)
    sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    echo 'PasswordAuthentication yes' >> /etc/ssh/sshd_config && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# ============================================================
# ESCALACIÓN DE PRIVILEGIOS — Vectores deliberadamente inseguros
# ============================================================

# Vector 1: sudo misconfiguration
# empleado puede ejecutar 'find' como root SIN contraseña
# Descubrimiento: sudo -l
# Explotación:   sudo find . -exec /bin/sh \; -quit
RUN echo 'empleado ALL=(root) NOPASSWD: /usr/bin/find' > /etc/sudoers.d/empleado && \
    chmod 440 /etc/sudoers.d/empleado

# Vector 2: SUID en python3
# Cualquier usuario puede usarlo para obtener shell root (GTFOBins)
# Descubrimiento: find / -perm -4000 -type f 2>/dev/null
# Explotación:   python3 -c 'import os; os.setuid(0); os.system("/bin/bash")'
RUN chmod u+s $(python3 -c 'import sys; print(sys.executable)')

# ============================================================
# FLAGS DEL EJERCICIO
# ============================================================
RUN echo 'FLAG{F4_SSH_ADM1N_BRUT3_CFT2026}' > /home/admin/flag.txt && \
    chmod 600 /home/admin/flag.txt && \
    chown admin:admin /home/admin/flag.txt && \
    echo 'FLAG{F4_SSH_R00T_PR1V_CFT2026}' > /root/flag.txt && \
    chmod 600 /root/flag.txt

# ============================================================
# ARCHIVOS DE REALISMO
# ============================================================

# Script con credenciales de DB (simula mala práctica de sysadmin)
RUN mkdir -p /home/admin/scripts && \
    echo '#!/bin/bash' > /home/admin/scripts/conectar_db.sh && \
    echo 'mysql -h 10.50.20.20 -u root -proot_compromised_pass cft_valparaiso' >> /home/admin/scripts/conectar_db.sh && \
    chmod 700 /home/admin/scripts/conectar_db.sh && \
    chown -R admin:admin /home/admin/scripts

# .bash_history del admin revela accesos a otros servicios internos
# Hallazgo clásico en pentests reales: historiales sin limpiar
RUN echo 'mysql -h 10.50.20.20 -u root -proot_compromised_pass cft_valparaiso' > /home/admin/.bash_history && \
    echo 'smbclient //10.50.20.50/confidencial -U empleado%empleado123' >> /home/admin/.bash_history && \
    echo 'ftp 10.50.20.30' >> /home/admin/.bash_history && \
    echo 'sudo find / -name "*.log" -exec cat {} \;' >> /home/admin/.bash_history && \
    echo 'cat /home/admin/scripts/conectar_db.sh' >> /home/admin/.bash_history && \
    chown admin:admin /home/admin/.bash_history

EXPOSE 22

CMD ["/usr/sbin/sshd", "-D"]
