{
  lib,
  config,
  ...
}:
let
  sensitiveSnippetFile = "${config.home.homeDirectory}/Nextcloud/Home/Sensitive/pet/snippet.toml";
in
{
  programs.pet = {
    enable = true;
    settings = {
      General = lib.mkForce {
        snippetfile = sensitiveSnippetFile;
        selectcmd = "fzf --ansi";
        color = true;
      };
    };
  };
}
