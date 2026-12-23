{ pkgs }:
pkgs.mkShell {
  name = "cpp-project";
  packages = with pkgs; [
    cmake
    ninja
    gnumake
    pkg-config
    ccache
    gdb
    clang-tools
  ];
  CMAKE_EXPORT_COMPILE_COMMANDS = "ON";
  CMAKE_GENERATOR = "Ninja";
  CMAKE_C_COMPILER_LAUNCHER = "ccache";
  CMAKE_CXX_COMPILER_LAUNCHER = "ccache";
}
