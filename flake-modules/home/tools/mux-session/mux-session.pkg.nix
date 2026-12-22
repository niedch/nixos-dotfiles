{
  pkgs,
  mux-session,
  homeDirectory ? "/home/nic",
}: let
  configFile = pkgs.runCommand "mux-session-config.toml" {} ''
    sed 's|/home/nic|${homeDirectory}|g' ${./config.toml} > $out
  '';
in
  pkgs.writeShellScriptBin "mux-session" ''
    exec ${mux-session}/bin/mux-session -f ${configFile} "$@"
  ''
