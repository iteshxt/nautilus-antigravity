# nautilus-antigravity

An extension for Nautilus (GNOME Files) File Manager which adds right-click menu options to open current/selected folders and files in the Antigravity IDE.

## Requirements

1. **Antigravity IDE**: The IDE must be installed on your system at `/opt/antigravity/antigravity-ide`.
2. **NautilusPython**: The Nautilus python bindings are required to run this extension.
   - **Debian/Ubuntu**: `sudo apt install python3-nautilus`
   - **Fedora**: `sudo dnf install nautilus-python`
   - **Arch Linux**: `sudo pacman -S python-nautilus`

## Installation

Run the following command in the terminal from this project directory:

```bash
./install.sh
```

This will automatically copy the extension files to your user extension directory (`~/.local/share/nautilus-python/extensions/`) and restart Nautilus.

## Uninstallation

To uninstall the extension, remove the installed files and restart Nautilus:

```bash
rm -rf ~/.local/share/nautilus-python/extensions/nautilus-antigravity.py
rm -rf ~/.local/share/nautilus-python/extensions/NautilusAntigravity
nautilus -q
```

---

<sub>Developed by [Itesh Tomar](https://iteshxt.me)</sub>

