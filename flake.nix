{
  description = "OpenVPN Certificate Manager";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (
        pkgs:
        let
          app = pkgs.buildDotnetModule {
            pname = "openvpn-certificate-manager";
            version = "0-unstable-${self.lastModifiedDate or "19700101000000"}-${
              self.shortRev or self.dirtyShortRev or "dirty"
            }";
            src = self;

            projectFile = "Gergo3.OpenVPNCertificateManager/Gergo3.OpenVPNCertificateManager.csproj";
            nugetDeps = ./nuget-deps.json;

            dotnet-sdk = pkgs.dotnet-sdk_9;
            dotnet-runtime = pkgs.dotnet-runtime_9;
            executables = [ "Gergo3.OpenVPNCertificateManager" ];

            nativeBuildInputs = [ pkgs.copyDesktopItems ];

            desktopItems = pkgs.lib.optional pkgs.stdenv.hostPlatform.isLinux (
              pkgs.makeDesktopItem {
                name = "openvpn-certificate-manager";
                exec = "Gergo3.OpenVPNCertificateManager";
                desktopName = "OpenVPN Certificate Manager";
                comment = "Manage OpenVPN users, servers and certificates";
                categories = [
                  "Network"
                  "Utility"
                ];
                terminal = false;
              }
            );

            runtimeDeps =
              with pkgs;
              lib.optionals stdenv.hostPlatform.isLinux [
                libGL
                libICE
                libSM
                fontconfig
                freetype
                dbus
                libx11
                libxcursor
                libxext
                libxfixes
                libxi
                libxrandr
              ];

            meta = with pkgs.lib; {
              description = "Manage OpenVPN users, servers and certificates";
              homepage = "https://github.com/Gergo3/open-vpn-certificate-manager";
              platforms = platforms.unix;
              mainProgram = "Gergo3.OpenVPNCertificateManager";
            };
          };
        in
        {
          default = app;
          openvpn-certificate-manager = app;
        }
      );

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/Gergo3.OpenVPNCertificateManager";
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            dotnet-sdk_9
          ];
        };
      });
    };
}
