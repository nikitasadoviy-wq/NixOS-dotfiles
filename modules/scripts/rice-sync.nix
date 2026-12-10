{ pkgs, ... }:
pkgs.writeShellScriptBin "rice-sync" (builtins.readFile ../../scripts/rice-sync)
