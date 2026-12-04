{
  description = "Owlbox RFID jukebox — ESPHome firmware + Home Assistant custom component";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          # Install into NixOS HA via:
          #   services.home-assistant.customComponents = [
          #     inputs.rfid-jukebox.packages.${pkgs.system}.home-assistant-component
          #   ];
          home-assistant-component = pkgs.buildHomeAssistantComponent {
            owner = "petterhs";
            domain = "rfid_jukebox";
            version = "0.1.0";
            src = self;
            meta = with pkgs.lib; {
              description = "RFID tag → Music Assistant playlist/folder jukebox for Home Assistant";
              homepage = "https://github.com/petterhs/rfid_jukebox";
              license = licenses.mit;
            };
          };

          default = self.packages.${system}.home-assistant-component;
        }
      );

      overlays.default = final: prev: {
        home-assistant-custom-components = (prev.home-assistant-custom-components or { }) // {
          rfid_jukebox = self.packages.${final.system}.home-assistant-component;
        };
      };

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              esphome
              esptool
              python3
            ];

            shellHook = ''
              echo "Owlbox ESPHome shell"
              echo "  esphome $(esphome version 2>/dev/null | head -1)"
              echo
              echo "Compile:  esphome compile esphome/jukebox.yaml"
              echo "Flash:    esphome run esphome/jukebox.yaml"
              echo "Logs:     esphome logs esphome/jukebox.yaml"
            '';
          };
        }
      );
    };
}
