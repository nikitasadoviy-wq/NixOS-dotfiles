{ ... }:
{
  networking = {
    nameservers = [ "127.0.0.1" ]; # Explicitly configure system DNS
    firewall = {
      allowedTCPPorts = [ 53 ];
      allowedUDPPorts = [ 53 ];
    };
  };
  # Disable systemd dns resolver
  services.resolved = {
    enable = false;
    settings = {
      Resolve = {
        Domains = [ "~." ];
        FallbackDNS = [ ]; # Empty to prevent bypass
        DNSOverTLS = "true";

        # github.com/systemd/systemd/issues/10579
        # dnssec = "allow-downgrade";
        DNSSEC = "false";
      };
    };
  };
  systemd.services = {
    unbound.stopIfChanged = false;
    adguardhome = {
      after = [
        "network.target"
        "unbound.service"
      ];
      requires = [ "unbound.service" ];
    };
  };
  services = {
    unbound = {
      enable = true;
      settings = {
        remote-control.control-enable = true;
        server = {
          # When only using Unbound as DNS, make sure to replace 127.0.0.1 with your ip address
          # When using Unbound in combination with pi-hole or Adguard, leave 127.0.0.1, and point Adguard to 127.0.0.1:PORT
          interface = [ "127.0.0.1" ]; # "::1"
          port = 5335;
          access-control = [
            "127.0.0.1 allow"
            "192.168.0.0/24 allow"
          ];

          # Privacy / Hardening
          hide-identity = true;
          hide-version = true;
          harden-glue = true;
          harden-dnssec-stripped = true;
          qname-minimisation = true;

          # Performance
          prefetch = true;
          prefetch-key = true; # may use slightly more cpu.
          use-caps-for-id = false;

          # Avoid fragmentation problems
          edns-buffer-size = 1232;

          # DNSSEC
          auto-trust-anchor-file = "/var/lib/unbound/root.key";
        };
        forward-zone = [
          {
            name = ".";
            forward-tls-upstream = "yes";
            forward-addr = [
              "9.9.9.9@853#dns.quad9.net"
              "149.112.112.112@853#dns.quad9.net"

              "1.1.1.1@853#cloudflare-dns.com"
              "1.0.0.1@853#cloudflare-dns.com"
            ];
          }
        ];
      };
    };
    adguardhome = {
      enable = true;
      mutableSettings = true;
      openFirewall = false;
      settings = {
        http = {
          address = "127.0.0.1:3005";
        };
        querylog = {
          enabled = true;
          size_memory = 1000;
          interval = "6h";
        };
        statistics = {
          enabled = true;
          interval = "1d";
        };
        dns = {
          ratelimit = 100;
          enable_dnssec = true;
          anonymize_client_ip = true;
          bind_hosts = [ "0.0.0.0" ];
          port = 53;
          allowed_clients = [
            "127.0.0.1"
            "192.168.0.0/24"
          ];
          upstream_dns = [ "127.0.0.1:5335" ];
          bootstrap_dns = [ "127.0.0.1:5335" ];
        };
        filtering = {
          protection_enabled = true;
          filtering_enabled = true;
          parental_enabled = false;
          safebrowsing_enabled = false;
          safe_search.enabled = false;
        };
        filters = [
          {
            enabled = true;
            url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/ultimate.txt";
            name = "HaGeZi Ultimate";
            id = 1;
          }
          {
            enabled = true;
            url = "https://big.oisd.nl";
            name = "OISD Big";
            id = 2;
          }
          {
            enabled = true;
            url = "https://adguardteam.github.io/AdGuardSDNSFilter/Filters/filter.txt";
            name = "AdGuard DNS filter";
            id = 3;
          }
          {
            enabled = true;
            url = "https://secure.fanboy.co.nz/fanboy-annoyance.txt";
            name = "Fanboy Annoyance";
            id = 4;
          }
          {
            enabled = true;
            url = "https://raw.githubusercontent.com/DandelionSprout/adfilt/refs/heads/master/BrowseWebsitesWithoutLoggingIn.txt";
            name = "Browse Websites Without Logging In";
            id = 5;
          }
        ];
      };
    };
  };
}
