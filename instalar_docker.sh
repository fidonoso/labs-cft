#!/bin/bash

# Evitar ejecutar como root directamente (el script usará sudo internamente cuando sea necesario)
if [ "$EUID" -eq 0 ]; then
  echo "[!] Por favor, ejecuta este script con tu usuario normal (usando ./instalar_docker.sh), no como root/sudo."
  exit 1
fi

# Definir variables de versiones
DOCKER_VERSION="26.1.4"
COMPOSE_VERSION="v2.27.1"
ARCH="x86_64"

echo "=========================================================="
echo "  Instalando Docker y Docker Compose (Modo Binario Estático)"
echo "=========================================================="

# 1. Descargar y extraer Docker Engine
echo -e "\n[*] Descargando Docker Engine v${DOCKER_VERSION}..."
wget -q --show-progress https://download.docker.com/linux/static/stable/${ARCH}/docker-${DOCKER_VERSION}.tgz -O /tmp/docker.tgz

echo "[*] Extrayendo binarios..."
tar -xzf /tmp/docker.tgz -C /tmp/

echo "[*] Moviendo binarios a /usr/bin/..."
sudo cp /tmp/docker/* /usr/bin/

# 2. Configurar el servicio de Systemd para el demonio (dockerd)
echo "[*] Creando el servicio en systemd para Docker..."
sudo bash -c 'cat > /etc/systemd/system/docker.service <<EOF
[Unit]
Description=Docker Application Container Engine
Documentation=https://docs.docker.com
After=network-online.target
Wants=network-online.target

[Service]
Type=notify
ExecStart=/usr/bin/dockerd
ExecReload=/bin/kill -s HUP \$MAINPID
LimitNOFILE=infinity
LimitNPROC=infinity
TimeoutStartSec=0
Delegate=yes
KillMode=process
Restart=on-failure
StartLimitBurst=3
StartLimitInterval=60s

[Install]
WantedBy=multi-user.target
EOF'

# 3. Levantar el servicio
echo "[*] Recargando systemd e iniciando el servicio de Docker..."
sudo systemctl daemon-reload
sudo systemctl enable docker
sudo systemctl start docker

# 4. Descargar e instalar Docker Compose
echo -e "\n[*] Descargando Docker Compose ${COMPOSE_VERSION}..."
sudo wget -q --show-progress "https://github.com/docker/compose/releases/download/${COMPOSE_VERSION}/docker-compose-linux-${ARCH}" -O /usr/bin/docker-compose

echo "[*] Asignando permisos de ejecución a Docker Compose..."
sudo chmod +x /usr/bin/docker-compose

# 5. Configurar permisos de usuario (Post-instalación)
echo -e "\n[*] Configurando el grupo docker para el usuario actual ($USER)..."
if ! getent group docker > /bin/null; then
  sudo groupadd docker
fi
sudo usermod -aG docker $USER

# Limpieza de archivos temporales
rm -rf /tmp/docker /tmp/docker.tgz

echo "=========================================================="
echo "             ¡Instalación Completada con Éxito!           "
echo "=========================================================="
echo "Versión de Docker instalada:"
docker --version
echo "Versión de Docker Compose instalada:"
docker-compose --version
echo "=========================================================="
echo "[!] IMPORTANTE: Para poder usar Docker sin 'sudo', debes"
echo "    cerrar sesión completamente de Kali Linux (o reiniciar)"
echo "    y volver a ingresar para que se apliquen los grupos."
echo "=========================================================="