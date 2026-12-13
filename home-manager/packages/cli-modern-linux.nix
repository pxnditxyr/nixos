# qalc CLI (Elephant's calc provider) comes from ../walker.nix.
{ pkgs, ... }: {
  home.packages = with pkgs; [
    playerctl
    qalculate-qt
  ];
}
