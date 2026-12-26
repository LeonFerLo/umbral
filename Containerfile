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
    && dnf clean all

# Configuración del sistema: escritorio tipo Windows, asociación de .exe, atajos
COPY system_files/ /

# Marca, nombres de apps y tema por defecto
COPY build/setup.sh /tmp/setup.sh
RUN UMBRAL_VERSION=${UMBRAL_VERSION} bash /tmp/setup.sh \
    && rm /tmp/setup.sh \
    && bootc container lint
