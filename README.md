
## VA-11 HALL-A inspired dots with sddm and grub themes
SDDM theme was made with [Silent](https://github.com/uiriansan/SilentSDDM) cus I'm lazy and it's not very usable if you have more than one user and change them constantly.
### Screenshots
| Workspaces  | Grub/SDDM |
| ------------- | ------------- |
| ![workspace1](https://github.com/happyzxzxz/valhallaDots/blob/main/screenshots/workspace1.png?raw=true)  | ![grub](https://github.com/happyzxzxz/valhallaDots/blob/main/screenshots/grub.png?raw=true)  |
| ![workspace2](https://github.com/happyzxzxz/valhallaDots/blob/main/screenshots/workspace2.png?raw=true)  | ![sddm](https://github.com/happyzxzxz/valhallaDots/blob/main/screenshots/sddm_screen_1.png?raw=true)  |
### What's used in here
|Part|Name|
|--|--|
|Compositor|[Hyprland](https://github.com/hyprwm/Hyprland)|
|Bar|[Waybar](https://github.com/Alexays/Waybar)|
|App launcher|[Vicinae](https://github.com/vicinaehq/vicinae)|
|Notifications|[Mako](https://github.com/emersion/mako)|
|Lock|[Hyprlock](https://github.com/hyprwm/hyprlock/)|
|Terminal|[Kitty](https://github.com/kovidgoyal/kitty)|
|Power menu|[Wlogout](https://github.com/ArtsyMacaw/wlogout)|
|Text editor|[VSCode](https://code.visualstudio.com/) and [Zeditor](https://zed.dev/)|
|VSCode theme|[My own](https://marketplace.visualstudio.com/items?itemName=karasevuy.va-11-hall-a-inspired-theme) + [Iconsolata](https://fonts.google.com/specimen/Inconsolata)|
|Zeditor theme|[Duskfox blurred](https://zed.dev/extensions/nvim-nightfox)|
|File manager|[Yazi](https://github.com/sxyazi/yazi)|
|Wallpapers|[swww](https://github.com/LGFae/swww)|
|GTK theme|[Tokyonight](https://github.com/Fausto-Korpsvart/Tokyonight-GTK-Theme) + [CBPW Font](https://www.dafont.com/cyberpunkwaifus.font)|
|[SDDM](https://wiki.archlinux.org/title/SDDM) theme|Can find in here|
|Grub theme|Can find in here|
|Web browser|[Firefox](https://www.firefox.com/en-US/)|
|Firefox theme|[Textfox](https://github.com/sheeeng/adriankarlen-textfox/blob/main/readme.md) + [Colors](https://color.firefox.com/?theme=XQAAAAIZAQAAAAAAAABBKYhm849SCia3ftKEGccwS-xMDPr6QjyjB45W7s1iIrDvVaYoZsTt435quL77NpKNXOiEBW9XzRKM3iEUw_DVsfcURsvuj49T9-mcIwM9uHfj0YsBCkfKEwqNkT7Nm0UI1W71UV1KkBM3rz1dbf97O4h3yVi4ooIvUG5qoXNA-RirnAw0B5IFSP3qXZuj9ChAd_BXtJg6q0fWmYPaCy6_rP7Bq7zzOdv_Y7_7AA) (need extension)|

I think that's mostly it. Keep in mind that all of this stuff you should install yourself if you want to, in this repo you can find only dots or themes. Installation script will ask if you want to install SDDM or GRUB themes tho (doesn't check for installation)
###
### Installation on NixOS

The NixOS module enables Hyprland and configures Hyprlock authentication. The Home
Manager module installs the themed desktop, fonts, and application dependencies
for the chosen user. Use NixOS 26.11 with the matching Home Manager release and
Hyprland 0.57 or newer.

Add this input to your system flake and replace the path with your checkout.
For a published revision containing these modules, use `github:DOMEHero/valhallaDots`.

```nix
inputs.valhallaDots.url = "path:/absolute/path/to/valhallaDots";
inputs.valhallaDots.inputs.nixpkgs.follows = "nixpkgs";
```

In your host module, with `inputs` available and Home Manager already imported,
replace `alice` with your username.

```nix
{ inputs, ... }:
{
  imports = [ inputs.valhallaDots.nixosModules.default ];
  valhallaDots.enable = true;

  home-manager.users.alice = {
    imports = [ inputs.valhallaDots.homeManagerModules.default ];
    valhallaDots.enable = true;
  };

  # Optional greeter and boot menu
  # valhallaDots.sddm.enable = true;
  # valhallaDots.grub.enable = true; # Requires GRUB to be configured already
  # valhallaDots.grub.fontSize = 36;
}
```

For standalone Home Manager, import `inputs.valhallaDots.homeManagerModules.default`
and set `valhallaDots.enable = true` in your home configuration. Apply it with
`home-manager switch` as well as rebuilding the system. With a non-flake setup,
import `nix/nixos.nix` and `nix/home.nix` directly from a local checkout.

The Hyprland session uses its own Kitty settings and starts Mako with a private
config. Neither replaces your global config or registers Mako for D-Bus activation
in other sessions. The module enables Hyprlock authentication but leaves idle
management to the session; it does not start Hypridle on every desktop.

Move conflicting files such as an existing `~/.config/hypr/hyprland.lua` aside
before the first activation. Run `sudo nixos-rebuild switch --flake .#your-host`
from your **system flake** directory, then select **Hyprland** at login, or run
`start-hyprland` from a TTY. Press **Super+Q** for Kitty, **Super+E** for Yazi,
**Super+R** for Vicinae, and **Super+L** to lock the screen.

These options go inside the Home Manager user configuration:

```nix
valhallaDots = {
  waybarVariant = "1366x768"; # Also "1920x1080" (default) or "1280x720"
  wallpaper = ./wallpaper.png; # Optional: defaults to Jill framed for widescreen
  weatherCity = "Shanghai"; # Omit to hide the weather widget
  zed.enable = true; # Optional Zed package and settings
  extraHyprlandConfig = ''
    hl.config({ input = { kb_layout = "us,ru" } })
  '';
};
```

For weather, put your WeatherAPI key in
`${XDG_CONFIG_HOME:-$HOME/.config}/valhalla/weather-api-key` and give the file mode
`0600`. The script reads the key at runtime. To use the Valhalla theme with an
existing Vicinae setup, select **Va-11 Hall-a** in Vicinae's **Set Theme** command.
Browser and editor extensions listed above can be installed separately.
On laptops that use brightnessctl's udev rules, add the desktop user to the
`video` group if their screen brightness keys require backlight access.

From the Valhalla checkout, `nix run path:$PWD#sddm-preview` opens the SDDM
theme in test mode. The greeter layout is designed around a 1920×1080 display.
For a Git-backed flake, include newly added files in Git before using `nix run .#sddm-preview`.

### Installation on other distributions

    git clone https://github.com/happyzxzxz/valhallaDots
    cd valhallaDots

    chmod +x install.sh
    ./install.sh
Don't forget to change `~/.config/hypr/hyprland.conf` for your configuration

### Changing the GRUB font on other distributions
It should work fine, but if your resolution is something else than **1920x1080** then you need to change font size:

    chmod +x changeFont.sh
    sudo ./changeFont.sh <size>
Where `<size>` is your font size. Default for FullHD is **42**
