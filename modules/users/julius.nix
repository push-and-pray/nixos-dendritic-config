{ inputs, ... }:
let
  user = "julius";
  inherit (inputs.self.lib) zsh;
in
{
  flake.modules.nixos.julius = {
    imports = [
      (zsh user)
    ];

    users.users.${user} = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
        "networkmanager"
        "video"
        "i2c"
        "tss"
        "dialout"
      ];
    };

    home-manager.users.${user} = {
      home.username = user;
      home.homeDirectory = "/home/${user}";
    };
  };
}
