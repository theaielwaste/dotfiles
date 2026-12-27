# Custom zsh functions

upall() {
  echo "🍺 Updating Homebrew & Casks..."
  brew update && brew upgrade && brew upgrade --cask --greedy
  brew cleanup --prune=all && brew doctor

  # Update Mac App Store apps (requires 'mas' installed via brew)
  if command -v mas &> /dev/null; then
    echo "\n🛍️ Updating Mac App Store apps..."
    mas upgrade
  fi

  # Update Oh My Zsh (if installed)
  if [ -d "$ZSH" ]; then
    echo "\n💻 Updating Oh My Zsh..."
    "$ZSH/tools/upgrade.sh"
  fi

  # Update global Node/npm packages (if installed)
  if command -v npm &> /dev/null; then
    echo "\n📦 Updating global npm packages..."
    npm update -g
  fi

  # Update Rust toolchains (if installed)
  if command -v rustup &> /dev/null; then
    echo "\n🦀 Updating Rust..."
    rustup update
  fi

  # Check for macOS system updates
  echo "\n🍏 Checking for macOS updates..."
  softwareupdate -i -a

  echo "\n✅ All updates complete!"
}
# p: one-shot AI query. Examples: `p whats 2 + 2`, `p kubectl secret decode grafana`
# Smart dispatch: if the answer looks like a runnable command, pre-type it into
# the next prompt (print -z). Otherwise print to stdout. Math/facts get printed,
# commands get queued for you to review and press Enter.
p() {
  emulate -L zsh
  setopt NO_GLOB
  if [ $# -eq 0 ]; then
    echo "usage: p <question or task>" >&2
    return 1
  fi
  local out
  out=$(command claude -p --model sonnet --no-session-persistence --tools "" --strict-mcp-config --system-prompt 'Answer in ONE line. No preamble, no explanation, no markdown, no code fences. For shell/kubectl/git/etc requests output only the command. For factual or math questions output only the answer.' "$*" \
        | tr -d '\000-\037' \
        | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  if [ -z "$out" ]; then
    return 1
  fi
  local first="${out%% *}"
  if [[ "$first" == [a-zA-Z_]* ]] && whence -p "$first" >/dev/null 2>&1; then
    print -z -- "$out"
  else
    print -r -- "$out"
  fi
}
alias p='noglob p'
