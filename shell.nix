{ pkgs ? import <nixpkgs> { } }:

pkgs.mkShell {
  nativeBuildInputs = [ pkgs.cmake pkgs.gnumake ];
  buildInputs = [ pkgs.ncurses ];

  # CMake's FindCurses module locates headers/libs via CMAKE_INCLUDE_PATH /
  # CMAKE_LIBRARY_PATH, which Nix's cc-wrapper doesn't populate on its own —
  # point it at ncurses' split dev/out outputs explicitly.
  shellHook = ''
    export CMAKE_INCLUDE_PATH="${pkgs.ncurses.dev}/include''${CMAKE_INCLUDE_PATH:+:$CMAKE_INCLUDE_PATH}"
    export CMAKE_LIBRARY_PATH="${pkgs.ncurses.out}/lib''${CMAKE_LIBRARY_PATH:+:$CMAKE_LIBRARY_PATH}"
  '';
}
