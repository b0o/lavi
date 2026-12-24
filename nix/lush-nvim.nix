{pkgs}:
pkgs.vimUtils.buildVimPlugin {
  pname = "lush.nvim";
  version = "2024-02-04";
  src = pkgs.fetchFromGitHub {
    owner = "rktjmp";
    repo = "lush.nvim";
    rev = "9c60ec2279d62487d942ce095e49006af28eed6e";
    hash = "sha256-ZDC2oirfDe/GqNx6+hivvNqdLutAxlBnSk51lf1yKqM=";
  };
  doCheck = false;
}
