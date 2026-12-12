{ lib, ... }:
let
  deviceIds = {
    atlas = "TMAHWWR-BPFLFF6-GL3757V-F55GQPB-SENS3VV-C7M23T2-MRYK3EX-XNKS4QA";
    ares = "M5QV37D-7575NOB-P2STDKH-6DZ5X6I-NRVN6AN-3JWT663-2Q2TJO7-BH7PPQ3";
    zeus = "JRBGALC-5R3JBF4-AYBVFJD-3W7AL5K-FPIQOOP-Z2CALMI-SHINRJY-TAGNIQD";
  };

  devices = lib.mapAttrs (name: id: {
    inherit id;
    addresses = [
      "tcp://${name}:22000"
      "dynamic"
    ];
  }) deviceIds;

  # Clients sync at `path`; atlas mirrors each folder under /var/lib/syncthing/sync/<id>.
  folders = {
    gemini-skills = {
      label = "Gemini Skills";
      path = "/home/julius/.gemini/skills";
    };
  };

  base =
    { config, ... }:
    let
      host = config.networking.hostName;
    in
    {
      sops.secrets = {
        "syncthing/cert" = {
          sopsFile = ../../../secrets/syncthing.yaml;
          key = "${host}/cert";
        };
        "syncthing/key" = {
          sopsFile = ../../../secrets/syncthing.yaml;
          key = "${host}/key";
        };
      };

      services.syncthing = {
        enable = true;
        openDefaultPorts = true;
        guiAddress = "127.0.0.1:8384";
        cert = config.sops.secrets."syncthing/cert".path;
        key = config.sops.secrets."syncthing/key".path;

        settings = {
          inherit devices;
          options = {
            localAnnounceEnabled = true;
            globalAnnounceEnabled = false;
            relaysEnabled = false;
            natEnabled = false;
            urAccepted = -1;
          };
        };
      };
    };
in
{
  flake.modules.nixos = {
    syncthing-server = {
      imports = [ base ];

      services.syncthing.settings = {
        gui.insecureSkipHostcheck = true;
        folders = lib.mapAttrs (id: folder: {
          inherit (folder) label;
          path = "/var/lib/syncthing/sync/${id}";
          devices = builtins.attrNames deviceIds;
          versioning = {
            type = "staggered";
            params = {
              cleanInterval = "3600";
              maxAge = "2592000";
            };
          };
        }) folders;
      };

      services.nginx.virtualHosts."syncthing.altanen.casa" = {
        useACMEHost = "altanen.casa";
        forceSSL = true;
        locations."/" = {
          proxyPass = "http://127.0.0.1:8384";
          proxyWebsockets = true;
        };
      };
    };

    syncthing-client = {
      imports = [ base ];

      services.syncthing = {
        user = "julius";
        group = "users";
        dataDir = "/home/julius";
        configDir = "/home/julius/.config/syncthing";

        settings.folders = lib.mapAttrs (_: folder: {
          inherit (folder) label path;
          devices = builtins.attrNames deviceIds;
        }) folders;
      };
    };
  };
}
