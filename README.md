# Drop Install

Download a `.deb` or `.rpm` on Omarchy and an installer opens.

A package icon on the bar lists the watched folders. It starts with Downloads;
add or remove any folder you like.

## Install

```
omarchy plugin add https://github.com/lAvArt/omarchy-drop-install --enable
```

## Remove

```
omarchy plugin remove io.github.lavart.drop-install
rm -rf ~/.config/omarchy-drop-install ~/.local/state/omarchy-drop-install
```

Apps you installed stay installed. Remove one with `sudo pacman -Rns <name>`.

## What happens to a new package

1. If the same name is in the official repositories or the AUR, those are offered first.
2. Otherwise, and only if you agree, the file is converted into a local Arch package.
3. Libraries it needs are matched to Arch packages; any that can't be found are listed.

Only files that arrive while the plugin is running are offered. Subfolders are
not watched.

## Before you convert

- A converted package is software Arch has not reviewed. Only install files you trust.
- Its setup scripts are not run, so services and drivers may not work.
- It does not update by itself.
- The plugin asks for your password only through `sudo pacman`, in a terminal you can read.

## Dependencies

`inotify-tools`, `gum`, `libarchive`, `base-devel`, and `yay` for the AUR check.
No data is sent anywhere except the usual `pacman` and AUR queries.

## License

MIT, see [LICENSE](LICENSE).
