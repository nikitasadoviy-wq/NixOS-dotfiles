{ host, pkgs, ... }:
let
  inherit (import ../../../../../hosts/${host}/variables.nix) clock24h terminal theme;
  palette = if theme == "gruvbox" then ''

          ${palette}
        '';
      };
    })
  ];
}
