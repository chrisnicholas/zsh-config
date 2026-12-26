# zsh config

zsh configurations I want to use everywhere regardless of what is in `~/.zshrc` for that computer.

## Usage

Clone this repo to some directory of your choosing.
Add the following to `~/.zshrc`:
```zsh
# Starship config for the main prompt. `configs/prompt.zsh` draws the transient prompt itself.
export STARSHIP_MAIN_PROMPT="$HOME/.config/starship/main_prompt.toml"

# Pick the keymap and put Homebrew (starship, fzf) on PATH before sourcing init.zsh:
# it adds key bindings to the current keymap and skips tools it can't find.
bindkey -e

source "cloned/repo/path/init.zsh"
```
