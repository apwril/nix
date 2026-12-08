{
  config,
  lib,
  modulesPath,
  self,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    "${self}/modules/nixos/hardware/laptop-server.nix"
  ];

  boot = {
    initrd.availableKernelModules = [
      "ahci"
      "nvme"
      "sd_mod"
      "uas"
      "xhci_pci"
    ];
    kernelModules = [ "kvm-intel" ];
    # prevent rtw8852be wifi dropouts from pcie aspm and low power mode
    extraModprobeConfig = ''
      options rtw89_pci disable_aspm_l1=1 disable_aspm_l1ss=1
      options rtw89_core disable_ps_mode=1
    '';
    loader = {
      timeout = 2;
      efi.canTouchEfiVariables = true;
      systemd-boot = {
        enable = true;
        configurationLimit = 10;
      };
    };
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-uuid/f163ce5d-8e5c-43db-ad88-6af3ea631eaf";
      fsType = "ext4";
      options = [ "noatime" ];
    };

    "/boot" = {
      device = "/dev/disk/by-uuid/D0CD-3D21";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };
  };

  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  services.thermald.enable = lib.mkDefault true;
}
