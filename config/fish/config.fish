# Fish shell configuration — portable multi-distro rice (Fastfetch, Starship, Zoxide, Eza, Bat)

set -gx PATH $HOME/.local/bin $HOME/.cargo/bin $PATH
set -g fish_greeting ""

# Modern CLI aliases
if type -q eza
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -la --icons --group-directories-first'
    alias lt='eza --tree --icons --level=2'
end

if type -q bat
    alias cat='bat --paging=never'
else if type -q batcat
    alias cat='batcat --paging=never'
end

# Rice & DriftWM shortcuts
alias wall='set-wallpaper'
alias wall-next='set-wallpaper --next'
alias wall-pick='set-wallpaper --pick'
alias drift-check='driftwm --check-config'

# NixOS-specific shortcuts (only active on NixOS)
if test -f /etc/NIXOS
    if test -x $HOME/nixos-config/apply.sh
        alias nrs='$HOME/nixos-config/apply.sh'
        alias nrc='nvim $HOME/nixos-config/configuration.nix'
    else
        alias nrs='sudo nixos-rebuild switch'
        alias nrc='sudo nvim /etc/nixos/configuration.nix'
    end
end

# Prompt, smart cd & Fastfetch greeting
if status is-interactive
    if type -q starship
        starship init fish | source
    end

    if type -q zoxide
        zoxide init fish | source
    end

    if type -q fastfetch
        fastfetch
    end
end
