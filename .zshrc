
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# No duplicate PATH/FPATH entries (Homebrew is added by both brew shellenv and /etc/paths.d)
typeset -U path fpath


# Homebrew shell completions (compinit runs once, later, in zinit's turbo block)
if type brew &>/dev/null
then
  FPATH="$(brew --prefix)/share/zsh/site-functions:${FPATH}"
fi


### Added by Zinit's installer
if [[ ! -f $HOME/.zinit/bin/zinit.zsh ]]; then
    print -P "%F{33}▓▒░ %F{220}Installing %F{33}DHARMA%F{220} Initiative Plugin Manager (%F{33}zdharma/zinit%F{220})…%f"
    command mkdir -p "$HOME/.zinit" && command chmod g-rwX "$HOME/.zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.zinit/bin" && \
        print -P "%F{33}▓▒░ %F{34}Installation successful.%f%b" || \
        print -P "%F{160}▓▒░ The clone has failed.%f%b"
fi

source "$HOME/.zinit/bin/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit


zinit light-mode depth=1 for \
	romkatv/powerlevel10k \
	OMZL::history.zsh \
	blockf OMZL::completion.zsh

POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true
# Load PowerLevel10K
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh



zinit wait lucid light-mode depth=1 for \
	atinit"zicompinit; zicdreplay; __load_gcloud_completion" \
		zdharma-continuum/fast-syntax-highlighting \
	zdharma-continuum/history-search-multi-word \
	atload"bindkey '^[[A' history-substring-search-up; \
			bindkey '^[[B' history-substring-search-down" \
		zsh-users/zsh-history-substring-search


# PATH
export PATH="$HOME/projects/mytools/bin:$HOME/.local/bin:$PATH"   # own scripts; pipx apps


# Python: pyenv (+ virtualenv plugin)
if command -v pyenv &>/dev/null; then
  eval "$(pyenv init - zsh)"
  command -v pyenv-virtualenv-init &>/dev/null && eval "$(pyenv virtualenv-init -)"
fi


# micromamba (conda-forge); envs live under ~/.local/share/mamba
if command -v micromamba &>/dev/null; then
  export MAMBA_EXE="$(command -v micromamba)"
  export MAMBA_ROOT_PREFIX="$HOME/.local/share/mamba"
  __mamba_setup="$("$MAMBA_EXE" shell hook --shell zsh --root-prefix "$MAMBA_ROOT_PREFIX" 2> /dev/null)"
  if [ $? -eq 0 ]; then
    eval "$__mamba_setup"
    micromamba activate base   # micromamba never auto-activates base, unlike conda
  else
    alias micromamba="$MAMBA_EXE"
  fi
  unset __mamba_setup
fi


# fzf key bindings (Ctrl-T files, Alt-C cd) and completion.
# Ctrl-R is left to history-search-multi-word: zinit loads it after this, so it overrides fzf's Ctrl-R.
command -v fzf &>/dev/null && source <(fzf --zsh)


# Google Cloud SDK (gcloud-cli cask)
if type brew &>/dev/null; then
  __gcloud_sdk="$(brew --prefix)/share/google-cloud-sdk"
  [[ -f "$__gcloud_sdk/path.zsh.inc" ]] && source "$__gcloud_sdk/path.zsh.inc"
fi
# gcloud completion needs compinit, so zinit calls this right after zicompinit
__load_gcloud_completion() {
  [[ -n "$__gcloud_sdk" && -f "$__gcloud_sdk/completion.zsh.inc" ]] && source "$__gcloud_sdk/completion.zsh.inc"
  unset __gcloud_sdk
  unfunction __load_gcloud_completion
}


# Terminal tab title: the last 2 folders of the current path, e.g. mytools/bin
# (%2~ = last 2 path parts, with ~ for home). Ghostty's own titles are off (no-title).
__set_tab_title() { print -Pn "\e]2;%2~\a" }
autoload -Uz add-zsh-hook
add-zsh-hook precmd  __set_tab_title   # before each prompt
add-zsh-hook preexec __set_tab_title   # keep it while a command runs

#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
