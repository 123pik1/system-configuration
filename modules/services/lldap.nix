{ config, ... }:
let
  ldapPort = 3890;
  ldapHttpPort = 17170;
in
{

  users.groups.lldap = { };

  users.users.lldap = {
    group = "lldap";
    isSystemUser = true;
  };

  sops.secrets."lldap_user_password" = {
    owner = "lldap";
    mode = "0400";
  };

  sops.secrets."lldap_jwt_secret" = {
    owner = "lldap";
    mode = "0400";
  };

  sops.secrets."lldap_key_seed" = {
    owner = "lldap";
    mode = "0400";
  };

  services.lldap = {
    enable = true;

    silenceForceUserPassResetWarning = false;
    settings = {
      ldap_port = ldapPort;
      http_port = ldapHttpPort;
      http_url = "https://ldap.123pik1.ovh";

      ldap_base_dn = "dc=123pik1,dc=ovh";
      ldap_user_dn = "123pik1";
      ldap_user_email = "123pik1@123pik1.ovh";
      force_ldap_user_pass_reset = false;

      database_url = "postgres:///lldap?host=/run/postgresql";

      ldap_user_pass_file = "${config.sops.secrets."lldap_user_password".path}";
      jwt_secret_file = "${config.sops.secrets."lldap_jwt_secret".path}";
      key_seed_file = "${config.sops.secrets."lldap_key_seed".path}";

    };
  };
}
