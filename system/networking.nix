{ config, pkgs, ... }:

{
  services.resolved = {
    enable = true;
    settings.Resolve = {
      Cache = "no";
      Domains = [ "~." ];
      DNSOverTLS = true;
      FallbackDNS = [];
      DNS = [
        "45.90.28.0#4457ba.dns.nextdns.io"
        "2a07:a8c0::#4457ba.dns.nextdns.io"
        "45.90.30.0#4457ba.dns.nextdns.io"
        "2a07:a8c1::#4457ba.dns.nextdns.io"
      ];
    };
  };

  networking.nameservers = [ "127.0.0.1" "::1" ];
  networking.networkmanager.enable = true;

  # Disable dhcpcd entirely
  networking.useDHCP = false;
  networking.dhcpcd.enable = false;
}
