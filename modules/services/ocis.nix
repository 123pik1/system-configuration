{
  config,
  pkgs,
  drivePort,
  dataDir,
  backupDir,
  domain,
  ...
}:
let

  configDir = "${dataDir}/config";
  storageDir = "${dataDir}/storage";
  logFile = "${dataDir}/log.log";
in
{

  sops.secrets."lldap_bind_user_password" = {

  };

  sops.templates."ocis.env" = {
    content = ''
      OCIS_LDAP_BIND_PASSWORD=${config.sops.placeholder."lldap_bind_user_password"}
    '';
  };

  virtualisation.oci-containers.containers.ocis = {
    image = "docker.io/owncloud/ocis:latest";
    autoStart = true;

    environmentFiles = [ config.sops.templates."ocis.env".path ];

    environment = {
      OCIS_URL = "https://drive.${domain}";
      OCIS_INSECURE = "true";
      OCIS_LOG_LEVEL = "warn";
      PROXY_TLS = "false";
      PROXY_ENABLE_BASIC_AUTH = "true";

      OCIS_EXCLUDE_RUN_SERVICES = "idm";
      OCIS_LDAP_URI = "ldap://172.17.0.1:${toString config.services.lldap.settings.ldap_port}";
      OCIS_LDAP_INSECURE = "true";
      OCIS_LDAP_BIND_DN = "uid=bind_user,ou=people,dc=123pik1,dc=ovh";

      OCIS_LDAP_USER_BASE_DN = "ou=people,dc=123pik1,dc=ovh";
      OCIS_LDAP_USER_OBJECTCLASS = "person";
      OCIS_LDAP_USER_FILTER = "(memberOf=cn=owncloud_group,ou=groups,dc=123pik1,dc=ovh)";
      OCIS_LDAP_LOGIN_ATTRIBUTES = "uid";

      OCIS_LDAP_USER_SCHEMA_ID = "ownCloudUUID";
      OCIS_LDAP_USER_SCHEMA_USERNAME = "uid";
      OCIS_LDAP_USER_SCHEMA_MAIL = "mail";
      OCIS_LDAP_USER_SCHEMA_DISPLAYNAME = "cn";

    };
    volumes = [
      "${configDir}:/etc/ocis"
      "${storageDir}:/var/lib/ocis"
    ];
    ports = [
      "127.0.0.1:${drivePort}:9200"
    ];
  };

  systemd.services.ocisBackup = {
    description = "Automatic backup for oCIS";

    startAt = "*-*-* 03:00:00";

    serviceConfig = {
      Type = "oneshot";
      User = "root";
      ExecStart = pkgs.writeShellScript "ocis-backup-script" ''
        echo "-- Backup start: $(${pkgs.coreutils}/bin/date) -- " >> ${logFile}

        ${pkgs.systemd}/bin/systemctl stop docker-ocis.service

        ${pkgs.rsync}/bin/rsync -aXvh --delete ${storageDir}/ ${backupDir}/ >> ${logFile} 2>&1

        ${pkgs.systemd}/bin/systemctl start docker-ocis.service

        echo "-- Backup end: $(${pkgs.coreutils}/bin/date) -- " >> ${logFile}
      '';
    };
  };

  environment.systemPackages = [ pkgs.rclone ];

}
