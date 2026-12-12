# Everything the configs in config/ expect to find.
#   brew bundle --file ~/dotfiles/Brewfile         install what is missing
#   brew bundle check --file ~/dotfiles/Brewfile   list what is missing
#
# New machine setup:
#   1. Symlink each folder:  ln -s ~/dotfiles/config/<name> ~/.config/<name>
#      (qbittorrent links as ~/.config/qBittorrent)
#   2. Load zsh from ~/.config/zsh, the only shell file outside this repo:
#      printf '%s\n' '# zsh config: ~/.config/zsh/{zshenv,zprofile,zshrc}' \
#        '[[ -r $HOME/.config/zsh/zshenv ]] && source "$HOME/.config/zsh/zshenv"' | sudo tee /etc/zshenv
#   3. brew bundle (this file)
#   4. Login items in launchd/ (Caps Lock to Esc, Ghostty in the background for
#      its global Cmd+Enter, Bitwarden SSH agent socket in ~/.ssh). First turn off
#      "Start automatically on login" in Bitwarden, then:
#      for p in ~/dotfiles/launchd/*.plist; do
#        cp "$p" ~/Library/LaunchAgents/
#        launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/"${p##*/}"
#      done
#   5. Allow Ghostty in System Settings > Privacy & Security > Accessibility
#      (needed for its global Cmd+Enter keybind)

# shell
brew "bat"             # cat alias, MANPAGER
brew "fzf"             # ctrl-t / ctrl-r / alt-c in zsh
brew "yazi"            # file manager, `lf` or ctrl-o in zsh

# editor
brew "neovim"
brew "ripgrep"         # telescope live_grep
brew "tree-sitter-cli" # builds nvim-treesitter parsers
brew "python"          # installs latest python

# media
brew "mpv"
brew "yt-dlp"
brew "ffmpeg"          # yt-dlp merging and embedding

# system
brew "htop"
brew "syncthing"
brew "xray"            # SOCKS on 127.0.0.1:10808 for the liatris-reality Firefox profile (config/firefox)

# apps
# cask "qbittorrent"
cask "ghostty"
cask "bitwarden"         # passwords and SSH agent (see launchd/)
cask "claude-code"
cask "firefox"

# brew "zegervdb/zathura/zathura"   # PDF viewer, third-party tap
