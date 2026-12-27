# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 RS-Key contributors

{
  description = "RS-Key terminal dashboard";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      fenix,
    }:
    flake-utils.lib.eachSystem [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ] (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        inherit (pkgs) lib;
        cargo = builtins.fromTOML (builtins.readFile ./Cargo.toml);
        manifest = cargo.package;
        toolchain = fenix.packages.${system}.stable.toolchain;
        rust = pkgs.makeRustPlatform {
          cargo = toolchain;
          rustc = toolchain;
        };
        # Cargo metadata needs to see these two patched crates outside the
        # firmware workspace. Only the fetched workspace manifest changes.
        importLock = rust.importCargoLock.override {
          fetchgit =
            args:
            let
              source = pkgs.fetchgit args;
            in
            if args.url != cargo.dependencies.rsk-slip39.git then
              source
            else
              pkgs.runCommand "rs-key-cargo-metadata" { } ''
                cp -R ${source} "$out"
                chmod u+w "$out/Cargo.toml"
                substituteInPlace "$out/Cargo.toml" --replace-fail '[workspace]' \
                  '[workspace]
                exclude = ["third_party/p256", "third_party/crypto-bigint"]'
              '';
        };
        linuxLibs = [
          pkgs.pcsclite
          pkgs.udev
        ];
        tui = rust.buildRustPackage {
          pname = manifest.name;
          inherit (manifest) version;
          src = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [
              ./Cargo.lock
              ./Cargo.toml
              ./src
              ./tests
              ./README.md
              ./LICENSE
              ./NOTICE
            ];
          };
          cargoDeps = importLock {
            lockFile = ./Cargo.lock;
            # All eight Git packages share the same source revision.
            outputHashes."rsk-slip39-0.1.0" = "sha256-VFgSu8Fb8XD0jTs7nluG3fVvT+2NgjQ4jvT61ofJmkE=";
          };
          nativeBuildInputs = [ pkgs.pkg-config ];
          buildInputs = lib.optionals pkgs.stdenv.hostPlatform.isLinux linuxLibs;
          # The CLI tests start the binary before Nix installs it.
          env = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
            RUSTFLAGS = "-C link-arg=-Wl,-rpath,${lib.makeLibraryPath linuxLibs}";
          };
          meta = {
            inherit (manifest) description;
            mainProgram = manifest.name;
            license = lib.licenses.agpl3Only;
          };
        };
        app = {
          type = "app";
          program = lib.getExe tui;
        };
      in
      {
        packages = {
          default = tui;
          rsk-tui = tui;
        };
        apps = {
          default = app;
          rsk-tui = app;
        };
        checks.rsk-tui = tui;
        devShells.default = pkgs.mkShell {
          inputsFrom = [ tui ];
          packages = [
            tui
            toolchain
            pkgs.git
          ];
        };
        formatter = pkgs.nixfmt;
      }
    );
}
