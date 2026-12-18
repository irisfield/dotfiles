# Every package the configs in this repo expect. Setup steps: README.md
#   brew bundle --file ~/dotfiles/Brewfile         install what is missing
#   brew bundle check --file ~/dotfiles/Brewfile   list what is missing

# shell
brew "bat"             # cat alias, MANPAGER
brew "fzf"             # ctrl-t / ctrl-r / alt-c in zsh
brew "yazi"            # file manager, `lf` or ctrl-o in zsh
brew "fd"              # yazi name search (s)

# editor
brew "neovim"
brew "ripgrep"         # telescope live_grep
brew "tree-sitter-cli" # builds nvim-treesitter parsers
brew "python"          # installs latest python

# media
brew "mpv"
brew "yt-dlp"
brew "ffmpeg"          # yt-dlp merging and embedding

# development
brew "gh"              # GitHub CLI
brew "xcode-build-server" # lets sourcekit-lsp (nvim) read .xcodeproj projects
tap "mobile-dev-inc/tap"     # trust once: brew trust --formula mobile-dev-inc/tap/maestro
brew "mobile-dev-inc/tap/maestro" # UI flows on the iOS simulator and Android emulator
cask "android-studio"  # Android SDK, emulator and its own JDK (see launchd/dev-env)

# system
brew "htop"
brew "syncthing"
brew "xray"            # SOCKS on 127.0.0.1:10808 for the liatris-reality Firefox profile (firefox/)

# apps
# cask "qbittorrent"
cask "ghostty"
cask "swiftbar"         # menu bar Mac care plugin (swiftbar/)
cask "bitwarden"         # passwords and SSH agent (see launchd/)
cask "claude-code"
cask "firefox"

# brew "zegervdb/zathura/zathura"   # PDF viewer, third-party tap
