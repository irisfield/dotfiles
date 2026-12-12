# dotfiles

macOS configuration. Nothing lives in `$HOME` except the symlinks into `~/.config`.

| Path | What it is |
|---|---|
| `config/` | One folder per program, each symlinked to `~/.config/<name>` |
| `launchd/` | Login items: a script and the plist that runs it at login |
| `firefox/` | Firefox profile settings (`user.js`), linked into a Firefox profile folder |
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
   global Cmd+Enter, and the Bitwarden SSH agent socket in `~/.ssh`. First turn
   off "Start automatically on login" in Bitwarden, or it starts before the
   socket path is set:

   ```sh
   for p in ~/dotfiles/launchd/*.plist; do
     cp "$p" ~/Library/LaunchAgents/
     launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/"${p##*/}"
   done
   ```

   The plists contain `/Users/irisfield`: launchd does not expand `~` or `$HOME`.

6. Point ssh at the Bitwarden agent in `~/.ssh/config`, and hide Bitwarden again
   once a key request is approved:

   ```sshconfig
   Host *
     IdentityAgent ~/.ssh/bitwarden-agent.sock
     PermitLocalCommand yes
     LocalCommand osascript -e 'tell application "System Events" to set visible of process "Bitwarden" to false' >/dev/null 2>&1 &
   ```

7. Allow Ghostty in System Settings > Privacy & Security > Accessibility, for
   its global Cmd+Enter.

8. Apply the macOS settings, then restart open apps:

   ```sh
   ~/dotfiles/macos-defaults
   ```

9. Optional: the liatris-reality Firefox profile. Setup steps are at the top of
   `firefox/liatris-reality/user.js`.
