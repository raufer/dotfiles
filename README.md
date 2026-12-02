# dotfiles

macOS terminal setup, managed with [chezmoi](https://chezmoi.io): zsh (Oh My Zsh + starship),
Ghostty, cmux, Zed, Neovim (NvChad), git (delta, mergiraf), Claude Code statusline and notify hook.

## Restore on a new Mac

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew install chezmoi gh
gh auth login
chezmoi init --apply raufer          # clones this repo and writes the files
brew bundle --global                 # installs everything in ~/.Brewfile
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
```

Oh My Zsh custom plugins (fzf-tab, fast-syntax-highlighting, zsh-history-substring-search,
you-should-use) live in `~/.oh-my-zsh/custom/plugins/` and are cloned separately.

## Day to day

```sh
chezmoi re-add                       # pull edits made in place into this repo
chezmoi cd && git commit -am "..." && git push
brew bundle dump --global --force    # refresh the Brewfile after installing things
```
