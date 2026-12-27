#!/usr/bin/env bash

set -euo pipefail

__dir="$(cd "$(dirname "$0")" && pwd)"

cleanup() {
  [ -x "${__dir}/pkg-cleanup.sh" ] && ${__dir}/pkg-cleanup.sh
}

on_exit() {
  trap - EXIT SIGINT SIGTERM
  cleanup
}

on_sigint() {
  on_exit
  trap - SIGINT
  kill -SIGINT $$
}

on_sigterm() {
  on_exit
  trap - SIGTERM
  kill -SIGTERM $$
}

trap on_exit EXIT
trap on_sigint SIGINT
trap on_sigterm SIGTERM

echo "Installing vim plugins"
vim -es -u ~/.vimrc -i NONE -c "PlugInstall" -c "qa"

echo "Installing zsh plugins"
ZSH_CUSTOM="${ZSH_CUSTOM:-${ZSH:-${HOME}/.oh-my-zsh}/custom}"
git clone https://github.com/zsh-users/zsh-completions "${ZSH_CUSTOM}/plugins/zsh-completions"
git clone https://github.com/zsh-users/zsh-autosuggestions "${ZSH_CUSTOM}/plugins/zsh-autosuggestions"
git clone https://github.com/Aloxaf/fzf-tab "${ZSH_CUSTOM}/plugins/fzf-tab"

echo "Installing oh-my-zsh"
sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/HEAD/tools/install.sh)" "" --unattended
mv "${HOME}/.zshrc" "${HOME}/.zshrc.post-oh-my-zsh"
mv "${HOME}/.zshrc.pre-oh-my-zsh" "${HOME}/.zshrc"

echo "Installing rbenv"
git clone https://github.com/rbenv/rbenv.git "${HOME}/.rbenv"
git clone https://github.com/rbenv/ruby-build.git "${HOME}/.rbenv/plugins/ruby-build"
echo "Installing latest ruby via rbenv"
RUBY_VERSION=$(rbenv install -l | grep -v - | tail -1) \
	&& rbenv install "${RUBY_VERSION}" \
	&& rbenv global "${RUBY_VERSION}"

echo "Installing uv"
curl -fsSL https://astral.sh/uv/install.sh | sh
uv self update
echo "Installing latest python via uv"
uv python install --default

echo "Installing n and node lts via n-install"
curl -L https://bit.ly/n-install | bash -s -- -y -n
npm config set allow-scripts=tilth,yarn,esbuild,@google/genai,protobufjs --location=user

echo "Installing Cargo"
curl https://sh.rustup.rs -sSf | sh

echo "Installing tilth"
cargo install tilth

echo "Installing lazygit"
curl -fsSL https://raw.githubusercontent.com/jesseduffield/lazygit/HEAD/install.sh | sh

echo "Installing herdr"
curl -fsSL https://herdr.dev/install.sh | sh

echo "Installing pi + extensions"
curl -fsSL https://pi.dev/install.sh | sh
pi install npm:pi-smart-fetch
pi install npm:pi-smart-web-search
pi install npm:pi-llama-reasoning
pi install npm:@foliox/transparent-compact-pi
pi install https://github.com/earendil-works/pi-claude-code
npx skills add jahala/tilth

echo "Installing Claude Code"
curl -fsSL https://claude.ai/install.sh | bash -s stable

echo "Done. Reloading SHELL"
SHELL=$(which zsh)
export SHELL; exec "${SHELL}" -l
