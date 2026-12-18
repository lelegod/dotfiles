{ config, pkgs, user, ... }:

let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
in

{
  home.username = user;
  home.homeDirectory = "/Users/${user}";
  home.stateVersion = "24.11";
  home.packages = with pkgs; [
    # cli i use constantly
    ripgrep   # fast search
    fd        # fast find
    fzf       # fuzzy finder
    typescript-language-server
    pyright   # python types, go-to-definition, hover
    ruff      # python lint + format, served over LSP by `ruff server`
    jq        # json on the command line
    lazygit
    neovim
    tree-sitter   # parser compiler; nvim-treesitter's main branch shells out to it
    visidata      # spreadsheet TUI; opens .xlsx directly, no conversion step
    poppler-utils # pdftotext, for pulling a PDF's words into a buffer
    # the font everything renders in; jetbrains mono has a taller x-height
    # than hack, so it reads larger at the same point size
    nerd-fonts.jetbrains-mono
  ];
  fonts.fontconfig.enable = true;
  home.sessionVariables.EDITOR = "nvim";

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;      # ghost text from history
    syntaxHighlighting.enable = true;  # commands turn green when valid
    initContent = ''
      bindkey '^f' autosuggest-accept

      # Ctrl-P pastes the system clipboard at the cursor, like a normal terminal
      paste-clipboard() { LBUFFER+="$(pbpaste)" }
      zle -N paste-clipboard
      bindkey '^P' paste-clipboard

      # compile + run a C++ file with real GCC (Homebrew), e.g. `run main.cpp < 1.in`
      run() { g++-16 -O2 -Wall "$1" -o /tmp/a && /tmp/a; }

      # herdr-manager (bin/herdr-manager) lives on PATH below; it's the
      # interactive picker over herdr sessions (view/stop/delete/attach),
      # kept as a standalone script since it's meant to grow more features.

      # conda — keep first so later PATH entries win over base env
      if [ -f "/opt/anaconda3/etc/profile.d/conda.sh" ]; then
        . "/opt/anaconda3/etc/profile.d/conda.sh"
      fi

      export PATH="$HOME/.local/bin:$PATH"   # native-installed CLIs (e.g. claude) live here
      export PATH="${dotfiles}/bin:$PATH"    # this repo's own scripts, e.g. herdr-manager

      export NVM_DIR="$HOME/.nvm"
      [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
      [ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"

      # pyenv binary is currently missing; guarded so this is a no-op until reinstalled
      export PYENV_ROOT="$HOME/.pyenv"
      [ -d "$PYENV_ROOT/bin" ] && export PATH="$PYENV_ROOT/bin:$PATH"
      command -v pyenv >/dev/null && eval "$(pyenv init - zsh)"

      export BUN_INSTALL="$HOME/.bun"
      export PATH="$BUN_INSTALL/bin:$PATH"

      # sdkman (Java versions); its docs say keep this last
      export SDKMAN_DIR="$HOME/.sdkman"
      [ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ] && . "$SDKMAN_DIR/bin/sdkman-init.sh"
    '';
    shellAliases = {
      ".." = "cd ..";
      add = "git add .";
      push = "git push";
      pull = "git pull";
      "g++" = "g++-16";                # Apple's g++ is clang, no bits/stdc++.h
    };
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$python$conda$cmd_duration$line_break$character";
      character = {
        success_symbol = "[❯](purple)";
        error_symbol = "[❯](red)";
      };
      cmd_duration.format = "[$duration]($style) ";
      # which python this shell will hand to anything it launches, nvim's LSP
      # included. starship owns the prompt, so the "(.venv)" prefix that
      # `activate` normally adds to PS1 is overwritten and never shown; without
      # these two modules an activated shell and a bare one look identical.
      python = {
        symbol = " ";
        style = "yellow";
        format = "[\${symbol}\${version}( \\($virtualenv\\))]($style) ";
      };
      conda = {
        symbol = " ";
        style = "yellow";
        format = "[$symbol$environment]($style) ";
      };
    };
  };

  # Edit-in-place: the real file stays in my repo, ~/.config just points at it.
  home.file.".config/wezterm".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/wezterm";
  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/nvim";
  home.file.".config/herdr".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr";
  # clangd on macOS reads its user config from here, not ~/.config
  home.file."Library/Preferences/clangd".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/clangd";
}
