{...}: {
  flake.modules.nixos.common-cache-config = {...}: {
    nix.settings = {
      substituters = [
        "http://dobby:5000"
        "https://hyprland.cachix.org"
        "https://nix-cache.duxlabs.dev" 
        "https://cache.nixos.org"
      ];
      trusted-public-keys = [
        "dobby:rrZQzoRX5Glj/0fX+bFGJ6YUPoxb3z/hg5K84k2G8yo="
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIITemDosxrE9/Kb+PfYvE="
        "dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0="
      ];
      connect-timeout = 5;
    };
  };
}
