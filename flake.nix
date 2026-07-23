{
  description = "Barnyard mod loader for Ultimate Chicken Horse";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      inherit (pkgs) lib;

      runtimeDependencies = map lib.getLib (
        with pkgs;
        [
          stdenv.cc.cc

          # Avalonia's X11 backend loads these with P/Invoke.
          libx11
          libice
          libsm
          libxi
          libxcursor
          libxext
          libxrandr

          # Rendering, fonts, and self-contained .NET runtime dependencies.
          fontconfig
          libglvnd
          icu
          openssl
          zlib
        ]
      );

      barnyard = pkgs.stdenv.mkDerivation {
        pname = "barnyard";
        version = "1.1.2";

        src = pkgs.fetchurl {
          url = "https://github.com/grcarette/Barnyard-Mod-Loader/releases/download/v1.1.2/Barnyard-v1.1.2-linux-x64.tar.gz";
          hash = "sha256-mB+f/Alh/sg2RpfNA+H6vbaQjL7mbEVWLMTE5s+rIdc=";
        };

        # The release archive contains files at its root.
        sourceRoot = ".";

        nativeBuildInputs = with pkgs; [
          autoPatchelfHook
          copyDesktopItems
          icoutils
          makeWrapper
        ];

        buildInputs = runtimeDependencies;
        inherit runtimeDependencies;

        dontBuild = true;

        # Stripping corrupts the data appended to this .NET single-file binary.
        dontStrip = true;

        desktopItems = [
          (pkgs.makeDesktopItem {
            name = "barnyard";
            desktopName = "Barnyard";
            comment = "Mod loader for Ultimate Chicken Horse";
            exec = "barnyard";
            icon = "barnyard";
            categories = [ "Game" ];
            terminal = false;
          })
        ];

        installPhase = ''
          runHook preInstall

          mkdir -p "$out/lib/barnyard" "$out/bin"

          install -m755 Barnyard "$out/lib/barnyard/Barnyard"
          install -m644 \
            Barnyard.ico \
            libHarfBuzzSharp.so \
            libSkiaSharp.so \
            "$out/lib/barnyard/"

          install -Dm644 LICENSE \
            "$out/share/licenses/barnyard/LICENSE"

          icotool --extract Barnyard.ico
          install -Dm644 Barnyard_1_32x32x32.png \
            "$out/share/icons/hicolor/32x32/apps/barnyard.png"

          makeWrapper \
            "$out/lib/barnyard/Barnyard" \
            "$out/bin/barnyard" \
            --prefix PATH : ${lib.makeBinPath [ pkgs.xdg-utils ]} \
            --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeDependencies} \
            --set-default SSL_CERT_FILE \
              ${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt

          runHook postInstall
        '';

        meta = {
          description = "Mod loader for Ultimate Chicken Horse";
          homepage = "https://github.com/grcarette/Barnyard-Mod-Loader";
          license = lib.licenses.mit;
          mainProgram = "barnyard";
          platforms = [ "x86_64-linux" ];
          sourceProvenance = with lib.sourceTypes; [
            binaryNativeCode
            binaryBytecode
          ];
        };
      };
    in
    {
      packages.${system} = {
        inherit barnyard;
        default = barnyard;
      };
    };
}
