# Umbral — compilar y probar la imagen
# Requiere: podman (como root), qemu-kvm, edk2-ovmf

IMAGE   ?= localhost/umbral:latest
FEDORA  ?= 44
BIB     ?= quay.io/centos-bootc/bootc-image-builder:latest
OVMF    ?= /usr/share/edk2/ovmf/OVMF_CODE.fd
OUT     := $(CURDIR)/output

.PHONY: build qcow2 iso run clean

## Construye la imagen de contenedor
build:
	sudo podman build --build-arg FEDORA_VERSION=$(FEDORA) -t $(IMAGE) .

## Disco listo para VM (usuario prueba/prueba)
qcow2: build
	mkdir -p $(OUT)
	sudo podman run --rm -it --privileged --pull=newer \
		--security-opt label=type:unconfined_t \
		-v $(CURDIR)/config/disk.toml:/config.toml:ro \
		-v $(OUT):/output \
		-v /var/lib/containers/storage:/var/lib/containers/storage \
		$(BIB) --type qcow2 --rootfs btrfs --local $(IMAGE)

## ISO instalable (instalador Anaconda) para USB o vSphere
iso: build
	mkdir -p $(OUT)
	sudo podman run --rm -it --privileged --pull=newer \
		--security-opt label=type:unconfined_t \
		-v $(OUT):/output \
		-v /var/lib/containers/storage:/var/lib/containers/storage \
		$(BIB) --type anaconda-iso --rootfs btrfs --local $(IMAGE)

## Arranca el qcow2 en QEMU/KVM con UEFI
run:
	qemu-system-x86_64 -enable-kvm -machine q35 -cpu host -smp 4 -m 6G \
		-bios $(OVMF) \
		-drive file=$(OUT)/qcow2/disk.qcow2,if=virtio,format=qcow2 \
		-device virtio-vga-gl -display gtk,gl=on \
		-nic user,model=virtio-net-pci

clean:
	sudo rm -rf $(OUT)
