# Umbral (nombre provisorio)

Sistema operativo con la experiencia de Windows 10 sobre kernel Linux.
Base: **Fedora Kinoite (atómico) + bootc**. Esta es la **Fase 1 (MVP)**.

## Qué trae esta versión

- Imagen atómica con actualizaciones A/B y vuelta atrás (heredado de Fedora Atomic).
- Escritorio tipo Windows 10: barra abajo con menú inicio, apps ancladas, bandeja, reloj y "mostrar escritorio".
- Botones de ventana a la derecha, doble clic para abrir, doble clic en la barra de título para maximizar, snap a los bordes y Alt+Tab con miniaturas.
- Atajos: Win+E, Win+D, Win+L (de Plasma) y Ctrl+Shift+Esc para el administrador de tareas.
- `.exe` y `.msi` se abren con doble clic en Wine, con un **prefijo por aplicación** (`umbral-run-exe`).

## Requisitos para compilar

Una máquina Fedora (o cualquier Linux con podman) con:

```bash
sudo dnf install podman qemu-kvm edk2-ovmf make
```

## Uso

```bash
make build      # imagen de contenedor
make qcow2      # disco para VM, usuario prueba / contraseña prueba
make run        # arrancarlo en QEMU/KVM
make iso        # ISO instalable (USB o vSphere)
```

Para cambiar la versión de Fedora: `make build FEDORA=45`.

En vSphere: subir `output/bootiso/install.iso`, crear una VM con firmware EFI, 4 vCPU, 6 GB de RAM y video 3D activado.

## Estructura

```
Containerfile                 imagen base
system_files/                 se copia tal cual a la raíz de la imagen
  etc/xdg/                    valores por defecto de KDE (ventanas, atajos, .exe)
  usr/bin/umbral-run-exe      lanzador de Wine con prefijo por app
  usr/share/plasma/look-and-feel/org.umbral.desktop/   distribución del escritorio
config/disk.toml              usuario de prueba para el qcow2
Makefile                      build / qcow2 / iso / run
```

## Cambiar el nombre

Buscar y reemplazar `umbral` / `Umbral` / `org.umbral.desktop` en todo el repo.

## Próximos pasos

1. Probar en VM y ajustar la distribución del panel y los atajos.
2. Branding propio: `os-release`, fondo, logo de arranque (Plymouth), tema de íconos.
3. CI en Gitea Actions: compilar y publicar la imagen en un registro, para actualizar con `bootc upgrade`.
4. Fase 2: gestor de VM (ISO de Windows → instalación desatendida → RemoteApp).
