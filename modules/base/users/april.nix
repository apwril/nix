let
  aprilSshKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINVLzKXoBVMvVQmWws3zTcROULwauF7cj+hYzEG0RJZM"
  ];
in
{
  users.users = {
    april = {
      isNormalUser = true;
      extraGroups = [ "wheel" ];
      openssh.authorizedKeys.keys = aprilSshKeys;
    };

    root.openssh.authorizedKeys.keys = aprilSshKeys;
  };

  security.sudo.wheelNeedsPassword = false;
}
