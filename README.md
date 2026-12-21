# dotfiles

macOS configuration. Nothing lives in `$HOME` except the symlinks into `~/.config`
and `~/.ssh/config`.

| Path | What it is |
|---|---|
| `config/` | One folder per program, each symlinked to `~/.config/<name>` |
| `launchd/` | Login items: a script and the plist that runs it at login |
| `firefox/` | Firefox profile settings (`user.js`), linked into a Firefox profile folder |
| `ssh/` | `config`, symlinked to `~/.ssh/config`, and the script it runs |
| `swiftbar/` | Menu bar plugin: battery temperature, with warnings about what wears the battery and SSD |
| `macos-defaults` | One-time macOS settings |
| `Brewfile` | Every package the configs expect |

## New machine

1. Install [Homebrew](https://brew.sh), then clone the repo:

   ```sh
   git clone git@github.com:irisfield/dotfiles.git ~/dotfiles
   ```

2. Install packages:

   ```sh
   brew bundle --file ~/dotfiles/Brewfile
   ```

3. Symlink the configs:

   ```sh
   for d in ~/dotfiles/config/*; do ln -s "$d" ~/.config/"${d##*/}"; done
   ```

4. Load zsh from `~/.config/zsh`. This is the only shell file outside this repo:

   ```sh
   printf '%s\n' '# zsh config: ~/.config/zsh/{zshenv,zprofile,zshrc}' \
     '[[ -r $HOME/.config/zsh/zshenv ]] && source "$HOME/.config/zsh/zshenv"' | sudo tee /etc/zshenv
   ```

5. Install the login items: Caps Lock to Esc, Ghostty in the background for its
   global Cmd+Enter, the Bitwarden SSH agent socket in `~/.ssh`, and the Android
   and Gradle folders under `~/.local/share` for apps opened from the Dock. First turn
   off "Start automatically on login" in Bitwarden, or it starts before the
   socket path is set:

   ```sh
   for p in ~/dotfiles/launchd/*.plist; do
     cp "$p" ~/Library/LaunchAgents/
     launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/"${p##*/}"
   done
   ```

   The plists contain `/Users/irisfield`: launchd does not expand `~` or `$HOME`.

6. Link the ssh config. It points ssh at the Bitwarden agent, and closes
   Bitwarden's window again once a key request is approved (`ssh/close-bitwarden`):

   ```sh
   mkdir -p -m 700 ~/.ssh
   ln -s ~/dotfiles/ssh/config ~/.ssh/config
   ```

   Private hosts go in `~/.ssh/config.local`, which is not in this repo. Restore it by hand.

7. Allow Ghostty in System Settings > Privacy & Security > Accessibility, for
   its global Cmd+Enter.
   If Ghostty is not in the list, drag `/Applications/Ghostty.app` into it.
   To reset the permission, switch it off and on. Do not remove it with "−":
   the shortcut then stops working until Ghostty is added again.
   Test from another app such as Finder, because inside Ghostty the shortcut
   works even without the permission.

8. Open SwiftBar and choose `~/dotfiles/swiftbar` as its plugin folder. In its
   settings, turn on launch at login. In System Settings > Battery, set the
   charge limit to 80% (the (i) next to Charging).

9. Apply the macOS settings, then restart open apps:

   ```sh
   ~/dotfiles/macos-defaults
   ```

10. Android: open Android Studio once and let its setup wizard install the SDK
    (into `~/Library/Android/sdk`), then create an emulator in Device Manager.
    Do this after step 5, or it creates `~/.android` and `~/.gradle`.

11. Xcode: download it from developer.apple.com, move it to `/Applications`, then:

    ```sh
    sudo xcode-select -s /Applications/Xcode.app
    sudo xcodebuild -license accept
    xcodebuild -runFirstLaunch
    xcodebuild -downloadPlatform iOS   # iOS simulator
    ```

    For Neovim to understand an Xcode project (not needed for Swift packages),
    run this once in the project folder, then build it once in Xcode:

    ```sh
    xcode-build-server config -project App.xcodeproj -scheme App
    ```

12. Optional: the liatris-reality Firefox profile. Setup steps are at the top of
   `firefox/liatris-reality/user.js`.
