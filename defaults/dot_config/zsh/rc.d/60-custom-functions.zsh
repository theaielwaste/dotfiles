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
