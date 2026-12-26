# Umbral — imagen base (Fase 1: MVP)
# Fedora Kinoite (KDE Plasma, atómico) + bootc
# Construir:  sudo podman build -t localhost/umbral:latest .

ARG FEDORA_VERSION=44
FROM quay.io/fedora/fedora-kinoite:${FEDORA_VERSION}

ARG UMBRAL_VERSION=0.1.0

# Wine (con Mono y Gecko ya incluidos, para que los .exe no pidan descargas),
# notificaciones y herramientas para máquinas virtuales VMware
RUN dnf -y install --skip-unavailable \
        wine \
        wine-mono \
        mingw32-wine-gecko \
        mingw64-wine-gecko \
        winetricks \
        libnotify \
        open-vm-tools-desktop \
        checkpolicy \
    && dnf clean all

# Regla de SELinux para que las DLL de 32 bits de Wine carguen en el sistema atómico
COPY build/umbral-wine.te /tmp/umbral-wine.te
RUN cd /tmp \
    && checkmodule -M -m -o umbral-wine.mod umbral-wine.te \
    && semodule_package -o umbral-wine.pp -m umbral-wine.mod \
    && semodule -i umbral-wine.pp \
    && rm -f /tmp/umbral-wine.*

# Configuración del sistema: escritorio tipo Windows, asociación de .exe, atajos
COPY system_files/ /

# Marca, nombres de apps y tema por defecto
COPY build/setup.sh /tmp/setup.sh
RUN UMBRAL_VERSION=${UMBRAL_VERSION} bash /tmp/setup.sh \
    && rm /tmp/setup.sh \
    && bootc container lint
