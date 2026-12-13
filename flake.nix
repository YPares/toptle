{
  description = "Toptle - Process monitor with terminal title integration";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  };

  outputs =
    inputs:
    let
      forEachSystem =
        f:
        with inputs.nixpkgs.lib;
        genAttrs systems.flakeExposed (
          system:
          f (
            mapAttrs (_: mapAttrs (_: getAttr system)) inputs
            // {
              pkgs = import inputs.nixpkgs { inherit system; };
            }
          )
        );
      mkApp = pkg: {
        type = "app";
        inherit (pkg) meta;
        program = "${pkg}/bin/${pkg.pname}";
      };
    in
    {
      packages = forEachSystem (
        { pkgs, ... }: with pkgs.python3Packages;
        rec {
          toptle = buildPythonApplication {
            pname = "toptle";
            version = "0.1.1";
            format = "pyproject";
            src = ./.;
            nativeBuildInputs = [
              setuptools
              wheel
            ];
            propagatedBuildInputs = [ psutil ];
            # Tests require interactive terminal features that don't work in nix build
            doCheck = false;
            meta = with pkgs.lib; {
              description = "Process monitor with terminal title integration";
              homepage = "https://github.com/YPares/toptle";
              license = licenses.mit;
              maintainers = [ ];
              platforms = platforms.unix;
            };
          };
          default = toptle;
        }
      );

      apps = forEachSystem ({ self, ... }: { default = mkApp self.packages.toptle; });
    };

}
