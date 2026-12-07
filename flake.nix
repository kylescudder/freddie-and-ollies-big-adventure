{
  description = "Freddie & Ollie's Big Adventure: local co-op cat puzzles (Godot 4.7)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAll =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
            }
          )
        );
      on = pkgs: pkg: nixpkgs.lib.meta.availableOn pkgs.stdenv.hostPlatform pkg;
      godotFor = pkgs: if on pkgs pkgs.godot_4_7 then pkgs.godot_4_7 else null;
    in
    {
      packages = forAll (
        pkgs:
        nixpkgs.lib.optionalAttrs (godotFor pkgs != null) {
          godot = godotFor pkgs;
          default = self.packages.${pkgs.stdenv.hostPlatform.system}.play;
          # Like how-to-zombie, play the writable checkout rather than a store copy.
          # Extra arguments go to Godot, e.g. `nix run . -- -e` for the editor.
          play = pkgs.writeShellApplication {
            name = "freddie-and-ollie";
            runtimeInputs = [
              pkgs.bash
              pkgs.coreutils
              pkgs.findutils
              (godotFor pkgs)
            ];
            text = ''
              if [ ! -f tools/godot ] || [ ! -f project.godot ] || [ ! -f game/scenes/main.tscn ]; then
                echo "Run this from the freddie-and-ollies-big-adventure checkout." >&2
                exit 1
              fi
              GODOT="${godotFor pkgs}/bin/godot" exec bash tools/godot "$@"
            '';
          };
        }
      );

      devShells = forAll (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.bash
            pkgs.coreutils
            pkgs.findutils
            pkgs.jq
            pkgs.shellcheck
          ]
          ++ nixpkgs.lib.optional (godotFor pkgs != null) (godotFor pkgs);
          shellHook =
            if godotFor pkgs != null then
              ''
                export GODOT="${godotFor pkgs}/bin/godot"
                echo "Godot ${(godotFor pkgs).version} ready. Play: tools/godot   Editor: tools/godot -e"
              ''
            else
              ''
                echo "nixpkgs has no Godot 4.7 for this platform; install it another way (see README)."
              '';
        };
      });
    };
}
