{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  inherit (fromTOML (builtins.readFile "${inputs.gitleaks-rules}/config/gitleaks.toml")) rules;

  atuinWithFilter = pkgs.writeShellScript "atuin-with-gitleaks" ''
    set -o pipefail

    if [[ $# == 5 && $1 == history && $2 == start && $3 == --hook && $4 == -- ]]; then
      # Use the built-in rules independently of the current project's config.
      if ! printf '%s\n' "$5" | (
        unset GITLEAKS_CONFIG GITLEAKS_CONFIG_TOML
        cd "${pkgs.gitleaks}" || exit 1
        exec ${lib.getExe pkgs.gitleaks} stdin --redact --ignore-gitleaks-allow --timeout 1
      ) >/dev/null 2>&1; then
        # An empty history ID tells the shell hook to skip this entry.
        exit 0
      fi
    fi

    exec ${lib.getExe pkgs.atuin} "$@"
  '';
in
{
  programs.atuin = {
    enable = true;
    package = pkgs.symlinkJoin {
      inherit (pkgs.atuin) pname version meta;
      paths = [ pkgs.atuin ];
      postBuild = ''
        ln -sf ${atuinWithFilter} "$out/bin/atuin"
      '';
    };
    flags = [
      "--disable-up-arrow"
    ];
    settings = {
      # Defaults for new installations (`atuin default-config`)
      sync.records = true;
      enter_accept = true;

      style = "compact";
      inline_height = 20;
      show_tabs = false;
      secrets_filter = false;

      # Use Gitleaks' ASCII word class to stay within Atuin's regex size limit.
      history_filter = map (
        rule: builtins.replaceStrings [ "\\\\" "\\w" ] [ "\\\\" "[A-Za-z0-9_]" ] rule.regex
      ) (builtins.filter (rule: rule ? regex) rules);

      sync_address = "https://atuin.app.rockwolf.eu";
    };
  };
}
