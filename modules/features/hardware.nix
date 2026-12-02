{
  flake.modules.nixos = {
    ssd = {
      services.fstrim.enable = true;
    };
    zswap = {
      boot.zswap = {
        enable = true;
        compressor = "zstd";
        zpool = "zsmalloc";
      };
    };
    nvidia = {
      services.xserver.videoDrivers = [ "nvidia" ];
      hardware = {
        graphics.enable = true;
        nvidia = {
          open = true;
          branch = "latest";
          modesetting.enable = true;
        };
        nvidia-container-toolkit.enable = true;
      };
    };
  };
}
