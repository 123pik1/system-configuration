{ config, ... }:
let

in
{
  sops.secrets."grafana_secret_key" = {
    owner = "grafana";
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
