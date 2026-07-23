# Barnyard Flake

An unofficial Nix flake for
[Barnyard](https://github.com/grcarette/Barnyard-Mod-Loader), a mod loader for
Ultimate Chicken Horse.

The flake packages the upstream self-contained Linux release, supplies its
native dependencies, and installs both the `barnyard` command and a desktop
entry.

## Requirements

- An `x86_64-linux` system
- Nix with flakes enabled
- The Steam version of Ultimate Chicken Horse

## Run Without Installing

```console
nix run github:ItsEthanDev/barnyard-flake
```

To inspect the package output:

```console
nix build github:ItsEthanDev/barnyard-flake#barnyard
ls result/share/applications/barnyard.desktop
```

## Install With Nix Profile

```console
nix profile install github:ItsEthanDev/barnyard-flake#barnyard
```

This adds the command and desktop entry to the user profile.

## Install With Home Manager

Add the flake to the `inputs` attribute set in your configuration's
`flake.nix`:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    barnyard = {
      url = "github:ItsEthanDev/barnyard-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

The `follows` declaration makes Barnyard use the same Nixpkgs revision as the
rest of your configuration.

### Standalone Home Manager

Pass your flake inputs to Home Manager modules with `extraSpecialArgs`:

```nix
outputs =
  inputs@{ nixpkgs, home-manager, ... }:
  {
    homeConfigurations."<profile>" =
      home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        extraSpecialArgs = { inherit inputs; };
        modules = [ ./home.nix ];
      };
  };
```

Then add Barnyard to `home.packages` in `home.nix`:

```nix
{ inputs, pkgs, ... }:

{
  home.packages = [
    inputs.barnyard.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
```

Apply the configuration, replacing `<profile>` with the name in
`homeConfigurations`:

```console
nix flake update barnyard
home-manager switch --flake .#<profile>
```

### Home Manager As A NixOS Module

When Home Manager is imported into a NixOS configuration, pass the inputs with
the NixOS Home Manager option instead:

```nix
{
  home-manager.extraSpecialArgs = { inherit inputs; };
  home-manager.users."<user>" = import ./home.nix;
}
```

The same `home.nix` example above can then add Barnyard to `home.packages`.
Apply the configuration with your normal rebuild command:

```console
nix flake update barnyard
sudo nixos-rebuild switch --flake .#<host>
```

## Desktop Entry

After the package is installed through a profile, Home Manager, or NixOS, it
should appear as **Barnyard** in the application menu. The package installs:

```text
share/applications/barnyard.desktop
share/icons/hicolor/32x32/apps/barnyard.png
```

The desktop entry can also be launched by its desktop ID:

```console
gtk-launch barnyard
```

A manually installed `~/.local/share/applications/barnyard.desktop` takes
precedence over a Nix-provided entry with the same name. Remove the manual entry
if an old launcher continues to appear.

## Use A Local Checkout

While developing or testing this flake, replace its GitHub input URL with an
absolute local path:

```nix
barnyard.url = "path:/absolute/path/to/barnyard-flake";
```

Then update the input and rebuild the consuming configuration.

## Platform Support

Upstream currently publishes the packaged Linux application only for x86-64,
so this flake exposes only `x86_64-linux` packages.

## License

The packaging in this repository is available under the [MIT License](LICENSE).
Barnyard is developed and licensed separately by its
[upstream project](https://github.com/grcarette/Barnyard-Mod-Loader).
