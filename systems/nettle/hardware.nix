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
    # disable bluetooth driver on rtl8852be combo card to prevent wifi antenna coexistence stalls
    blacklistedKernelModules = [
      "btusb"
      "btrtl"
    ];
    kernelParams = [ "pcie_aspm=off" ];
    # prevent rtw8852be wifi dropouts and latency spikes from pcie aspm, clkreq, and power save
    extraModprobeConfig = ''
      options rtw89_pci disable_aspm_l1=1 disable_aspm_l1ss=1 disable_clkreq=1
      options rtw89_core disable_ps_mode=1
      options cfg80211 ieee80211_regdom=GB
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

  powerManagement.cpuFreqGovernor = "performance";

  services.thermald.enable = lib.mkDefault true;
}
