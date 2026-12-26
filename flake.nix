{
  description = "Approval-gated command proxy daemon";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        version = "0.0.1-alpha.0";
      in
      {
        packages = rec {
          default = cmd-proxyd;

          cmd-proxyd = pkgs.buildGo127Module {
            pname = "cmd-proxyd";
            inherit version;
            src = ./.;
            subPackages = [ "cmd/cmd-proxyd" ];
            vendorHash = null;
            meta = with pkgs.lib; {
              description = "Approval-gated command proxy daemon";
              homepage = "https://github.com/suorcd/cmd-proxyd";
              license = licenses.mit;
              maintainers = [ ];
            };
          };

          # OCI image for k3s. Build with:
          # nix build .#cmd-proxyd-image
          # Load with: docker load < result
          cmd-proxyd-image = pkgs.dockerTools.buildLayeredImage {
            name = "cmd-proxyd";
            tag = version;
            contents = [
              cmd-proxyd
              pkgs.cacert
            ];
            config = {
              Entrypoint = [ "/bin/cmd-proxyd" ];
              ExposedPorts = {
                "8471/tcp" = { };
              };
              User = "65534:65534";
            };
          };
        };

        checks = {
          cross-build =
            pkgs.runCommand "cmd-proxyd-cross-build"
              {
                nativeBuildInputs = [ pkgs.go_1_27 ];
                src = ./.;
              }
              ''
                export HOME="$TMPDIR"
                export GOCACHE="$TMPDIR/go-cache"
                export GOPATH="$TMPDIR/go"
                cp -r "$src" source
                chmod -R u+w source
                cd source
                for os in linux darwin; do
                  for arch in amd64 arm64; do
                    echo "cross-build $os/$arch cmd-proxyd"
                    CGO_ENABLED=0 GOOS=$os GOARCH=$arch \
                      go build -buildvcs=false -o /dev/null ./cmd/cmd-proxyd
                  done
                done
                touch "$out"
              '';
        };

        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            go_1_27
            goreleaser
            gnumake
            gotools
            golangci-lint
          ];

          shellHook = ''
            echo "cmd-proxyd Dev Environment loaded."
            echo "Go version: $(go version)"
          '';
        };
      }
    );
}
