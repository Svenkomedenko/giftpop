# dotos builder: Debian trixie with Debian's own live-build.
# Used by docker-build.sh and by the GitHub Actions workflow.
FROM debian:trixie

ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      live-build debootstrap debian-archive-keyring apt-utils wget \
      xorriso squashfs-tools mtools dosfstools cpio \
      grub-pc-bin grub-efi-amd64-bin grub-efi-amd64-signed shim-signed \
      syslinux syslinux-common isolinux \
      librsvg2-bin fonts-inter fonts-noto-core \
      python3 rsync zip unzip file ca-certificates curl xz-utils procps sudo \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /dotos
ENTRYPOINT ["/dotos/build.sh"]
CMD ["all"]
