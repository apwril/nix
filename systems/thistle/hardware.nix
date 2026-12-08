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
      "nvme"
      "rtsx_pci_sdmmc"
      "sd_mod"
      "uas"
      "xhci_pci"
    ];
    kernelModules = [ "kvm-amd" ];
    # prevent rtw8822ce wifi dropouts from pcie aspm and deep power save
    extraModprobeConfig = ''
      options rtw88_pci disable_aspm=1
      options rtw88_core disable_lps_deep=1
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
      device = "/dev/disk/by-uuid/87fa6dd2-23b4-49bd-8d22-6ab4dac4cd71";
      fsType = "ext4";
      options = [ "noatime" ];
    };

    "/boot" = {
      device = "/dev/disk/by-uuid/BBD2-056E";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };
  };

  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # cap battery charge at ~60% for 24/7 ac operation on lenovo ideapad
  services.udev.extraRules = ''
    ACTION=="add|change", SUBSYSTEM=="platform", DRIVER=="ideapad_acpi", ATTR{conservation_mode}="1"
  '';
}
