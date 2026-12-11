{ config, ... }:
let

in
{
  sops.secrets."grafana_secret_key" = {
    owner = config.services.grafana.user;
    group = config.services.grafana.group;
    mode = "0400";
  };

  services.grafana = {
    enable = true;
    settings = {
      server = {
        http_addr = "127.0.0.1";
        http_port = 3000;

      };
      security = {
        secret_key = "$__file{${config.sops.secrets."grafana_secret_key".path}}";
      };
    };
  };
}
