{ config, ... }:
let

in
{
  services.prometheus = {
    enable = true;
    port = 9090;
    listenAddress = "127.0.0.1";

    exporters = {
      node = {
        enable = true;
        enabledCollectors = [ "systemd" ];
        port = 9100;
        listenAddress = "127.0.0.1";
      };
      postgres = {
        enable = true;
        port = 9187;
        listenAddress = "127.0.0.1";
        runAsLocalSuperUser = true;
      };

      scrapeConfig = [
        {
          job_name = "node";
          scrape_interval = "15s";
          static_configs = [
            { targets = [ "127.0.0.1:${toString config.services.prometheus.exporters.node.port}" ]; }
          ];
        }
        {
          job_name = "postgres";
          scrape_interval = "30s";
          static_configs = [
            { targets = [ "127.0.0.1:${toString config.services.prometheus.exporters.postgres.port}" ]; }
          ];
        }
      ];
    };

  };
}
