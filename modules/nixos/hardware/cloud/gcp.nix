{
  lib,
  modulesPath,
  ...
}:
{
  imports = [
    (modulesPath + "/virtualisation/google-compute-config.nix")
  ];

  # disable os login hooks since this host uses ssh keys
  security.googleOsLogin.enable = lib.mkForce false;

  boot = {
    initrd.availableKernelModules = [
      "nvme"
      "sd_mod"
      "sr_mod"
      "virtio_pci"
      "virtio_scsi"
    ];
    kernelModules = [
      "8021q"
      "gve"
    ];
    loader = {
      timeout = lib.mkForce 1;
      grub = {
        enable = true;
        device = lib.mkForce "nodev";
        efiSupport = true;
        efiInstallAsRemovable = true;
        configurationLimit = lib.mkForce 10;
      };
    };
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/ESP";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };
}
