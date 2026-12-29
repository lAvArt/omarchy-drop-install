# Drop Install

Download a `.deb` or `.rpm` on [Omarchy](https://omarchy.org) and an installer opens. It looks for a proper Arch or AUR
package first, and converts the downloaded file only if you say so.

<p align="center"><img src="preview.png" alt="The Drop Install panel with two watched folders, and the installer window offering an AUR package or converting the downloaded file" width="800"></p>

## What you get

- **An installer that opens by itself** when a package lands in a folder you chose. It starts with Downloads.
- **The better package first.** If the app is in the official repositories or the AUR, that is offered before anything else.
- **Conversion when there is nothing better.** The file becomes a normal Arch package that `pacman` can remove.
- **A panel on the bar** to add and remove watched folders. English and Arabic.
- **No surprises.** Nothing is installed until you choose it in the installer window.

## Install

```bash
omarchy plugin add https://github.com/lAvArt/omarchy-drop-install --enable
```

A package icon appears on the bar. Click it to see your watched folders.

## How it works

1. You download a package, for example `notes-app_2.4.1_amd64.deb`.
2. A terminal window opens, makes a private copy of the file, and shows its name, version and architecture. Everything
   after this uses that copy.
3. If the official repositories or the AUR have the same name, you can pick that instead.
4. Otherwise, if you agree, the file is unpacked, its libraries are matched to Arch packages, and it is installed as
   `notes-app-local`. Libraries that can't be found are listed, and you are asked before it goes on.

Only files that arrive while the plugin is running are offered, and subfolders are not watched. If many arrive at once,
at most three installers open in 30 seconds.

## Before you convert

A converted package is software that Arch has not reviewed. **Only install files you trust.**

- **Setup scripts are never run**, so services and drivers may not work. The installer tells you when a package has them.
- **It does not update by itself.** Download the new version and install it again.
- **Every file is checked before it is installed.** Files outside an app's usual folders, such as services and scheduled
  jobs, are listed and need a second yes.
- **Some packages are refused**: those that touch sudo, login, account or pacman files, `/usr/local`, or anything outside
  `/etc`, `/opt`, `/srv`, `/usr` and `/var`.
- **There are limits**: 2 GB for the file, 8 GB and 200,000 files unpacked, and a time limit on each step before pacman runs.
  When time is up, or when you close the window, every program the step started is stopped.
- **Setuid programs lose that right**, so an app that relies on it may not work fully.
- **Your password** is only asked for by `sudo pacman`, or by `yay` for an AUR build, in a window you can read.

## Remove an app

Converted apps end in `-local`:

```bash
sudo pacman -Rns notes-app-local
```

## Remove the plugin

```bash
omarchy plugin remove io.github.lavart.drop-install
rm -rf ~/.config/omarchy-drop-install ~/.local/state/omarchy-drop-install
```

The second line deletes the folder list and the record of files already offered. Apps you installed stay installed.

## Requirements

- Omarchy 4. Tested on 4.6.2.
- `inotify-tools`, `gum`, `libarchive` and `base-devel`, plus `yay` for the AUR check.

**Plain Arch:** the icon, panel and folder watching need Omarchy. The installer itself uses only the tools above, so
`bash bin/drop-install install FILE` should work in a terminal, but that is not tested.

## Privacy

No account and no tracking. The plugin goes online only through `pacman` and `yay`: to look up the package name, fetch
pacman's file list and download what you choose to install.

## License

[MIT](LICENSE)
