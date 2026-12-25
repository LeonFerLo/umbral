# Umbral — imagen base (Fase 1: MVP)
# Fedora Kinoite (KDE Plasma, atómico) + bootc
# Construir:  sudo podman build -t localhost/umbral:latest .

ARG FEDORA_VERSION=44
FROM quay.io/fedora/fedora-kinoite:${FEDORA_VERSION}

# Wine para correr .exe/.msi + notificaciones de escritorio
RUN dnf -y install \
        wine \
        winetricks \
        libnotify \
    && dnf clean all

# Configuración del sistema: shell tipo Windows, asociación de .exe, atajos
COPY system_files/ /

RUN chmod 0755 /usr/bin/umbral-run-exe \
    && bootc container lint
