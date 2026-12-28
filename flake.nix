{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      nixpkgs,
      ...
    }:
    let
      lib = nixpkgs.lib;
      eachSystem = lib.genAttrs lib.systems.flakeExposed;
      pkgsFor = eachSystem (system: import nixpkgs { localSystem = system; });
    in
    {
      devShells = eachSystem (
        system:
        let
          pkgs = pkgsFor.${system};
        in
        {
          default = pkgs.mkShell {
            name = "hyprsplit";
            buildInputs = [
              (pkgs.lua.withPackages (
                ps: with ps; [
                  luacheck # static analysis
                  busted # unit tests
                  inspect # pretty-print
                ]
              ))
              pkgs.luarocks
              pkgs.stylua
            ];
            shellHook = ''
              echo "Lua development shell ready! $(lua -v 2>&1 | head -1)"
            '';
          };
        }
      );
    };
}
