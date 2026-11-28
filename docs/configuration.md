# Configuration and palette maintenance

## Layout

Mango loads `config/mango/config.conf` and sources `settings.conf`, `environment.conf`, generated `colors.conf`, `appearance.conf`, `effects.conf`, `input.conf`, `rules.conf`, `binds.conf` and `autostart.conf`. The include order puts environment and palette settings before visuals and behavior.

App configuration stays in each application's normal XDG directory. Runtime scripts are under `~/.config/mango/scripts/`, organized by purpose. Administrative tools such as `scripts/hardware-audit.sh` and `scripts/configure-services.sh` remain repository tools and are not installed as desktop scripts.

## Change the desktop colors

1. Edit only `~/.config/mango/colors/palette.conf`. The base section defines shared semantic colors; app sections define format conversions, opacity variants and app-specific values.
2. Regenerate all native color files:

   ```sh
   "${XDG_CONFIG_HOME:-$HOME/.config}/mango/colors/generate-colors.sh"
   ```

3. Restart or reload the affected applications.

Generated files are native application output and should not be edited directly. The generator uses Bash only, validates palette entries and writes Mango, Kitty, Rofi, Waybar, Mako, wlogout and swaylock-native formats. Mango, Kitty, Rofi, Waybar, Mako and wlogout use their native include mechanisms. Swaylock's generated config is complete because its documented config has no include directive. If you rerun the installer after editing the installed palette, it detects that edit and uses it to regenerate the app colors.

## Script locations

Desktop scripts are installed under `~/.config/mango/scripts/`; editing one there changes the live script. The installer preserves executable permissions and records each deployed file in its managed-file inventory. Re-running installation leaves modified managed files in place. The uninstaller removes unchanged project copies, restores recorded pre-install backups and preserves modified files.
