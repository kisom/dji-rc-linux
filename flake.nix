{
  description = "Linux joystick driver for DJI RC smart controllers";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        # CMake's FindCurses module locates headers/libs via CMAKE_INCLUDE_PATH /
        # CMAKE_LIBRARY_PATH, which Nix's cc-wrapper doesn't populate on its own —
        # point it at ncurses' split dev/out outputs explicitly.
        cursesIncludeFlag = "-DCMAKE_INCLUDE_PATH=${pkgs.ncurses.dev}/include";
        cursesLibraryFlag = "-DCMAKE_LIBRARY_PATH=${pkgs.ncurses.out}/lib";
      in
      {
        packages.default = pkgs.stdenv.mkDerivation {
          pname = "dji-rc-joystick";
          version = "0.1.0";
          src = ./.;

          nativeBuildInputs = [ pkgs.cmake ];
          buildInputs = [ pkgs.ncurses ];

          cmakeFlags = [ cursesIncludeFlag cursesLibraryFlag ];

          installPhase = ''
            runHook preInstall
            mkdir -p $out/bin
            cp dji-rc-joystick $out/bin/
            runHook postInstall
          '';

          meta = with pkgs.lib; {
            description = "Linux joystick driver for DJI RC smart controllers";
            homepage = "https://github.com/stiad/dji-rc-linux";
            license = licenses.mit;
            platforms = platforms.linux;
            mainProgram = "dji-rc-joystick";
          };
        };

        devShells.default = pkgs.mkShell {
          nativeBuildInputs = [ pkgs.cmake pkgs.gnumake ];
          buildInputs = [ pkgs.ncurses ];

          shellHook = ''
            export CMAKE_INCLUDE_PATH="${pkgs.ncurses.dev}/include''${CMAKE_INCLUDE_PATH:+:$CMAKE_INCLUDE_PATH}"
            export CMAKE_LIBRARY_PATH="${pkgs.ncurses.out}/lib''${CMAKE_LIBRARY_PATH:+:$CMAKE_LIBRARY_PATH}"
          '';
        };
      });
}
