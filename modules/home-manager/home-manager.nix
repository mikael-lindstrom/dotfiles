{ config, system, src, pkgs, unstable-pkgs, neovim-flake, ... }:

let
  configDir = "${src}/config";
in
{
  home.stateVersion = "24.11";

  home.packages = [
    pkgs.argocd
    pkgs.aws-vault
    pkgs.awscli2
    pkgs.cargo
    pkgs.git
    pkgs.go
    pkgs.inetutils
    pkgs.fastfetch
    pkgs.k9s
    pkgs.kubectl
    pkgs.kubernetes-helm
    pkgs.ripgrep
    pkgs.tmux
    pkgs.xq
    neovim-flake.packages.${system}.default
    unstable-pkgs.opencode
  ];

  home.file = { };
  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  xdg.enable = true;
  xdg.configFile = {
    "ghostty".source = "${configDir}/ghostty";
    "opencode/cli.json".source = "${configDir}/opencode/cli.json";
    "opencode/opencode.json".source = "${configDir}/opencode/opencode.json";
    "starship.toml".source = "${configDir}/starship.toml";
  };

  home.sessionVariables = {
    AWS_VAULT_PROMPT = "ykman";
    EDITOR = "nvim";
  };

  home.shellAliases = {
    "cat" = "bat";
    "ll" = "ls -lh";
    "la" = "ls -lah";
    "vim" = "nvim";
    "gswf" = "git branch | fzf | xargs git switch";
  };

  # Disable manual generation to avoid builtins.toFile warning
  # Issue: https://github.com/nix-community/home-manager/issues/7935
  manual.manpages.enable = false;

  programs.home-manager.enable = true;

  programs.claude-code = {
    enable = true;
    package = unstable-pkgs.claude-code;
    settings = {
      # No co-author trailer on commits or footer on pull requests.
      attribution = {
        commit = "";
        pr = "";
      };
    };
  };

  programs.git = {
    enable = true;
    settings = {
      safe.bareRepository = "explicit";
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = false;
    extensions = [
      unstable-pkgs.gh-stack
    ];
  };

  programs.bash = {
    enable = true;
  };

  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "kubectl"
      ];
      theme = "agnoster";
    };
  };

  programs.bat = {
    enable = true;
    config.theme = "ansi";
  };

  programs.starship = {
    enable = true;
  };

  programs.fzf = {
    enable = true;
    package = pkgs.fzf;
  };

  programs.zoxide = {
    enable = true;
  };

  programs.tmux =
    {
      enable = true;
      terminal = "screen-256color";
      historyLimit = 10000;
      clock24 = true;
      mouse = true;
      prefix = "C-a";
      escapeTime = 10;
      sensibleOnTop = false;
      extraConfig = ''
        set -s extended-keys on
        set -s extended-keys-format csi-u
        set-option -sa terminal-features ",ghostty:RGB,extkeys,bpaste"
        bind -r j resize-pane -D 5
        bind -r k resize-pane -U 5
        bind -r l resize-pane -R 5
        bind -r h resize-pane -L 5
        bind m resize-pane -Z

        unbind %
        bind | split-window -h -c "#{pane_current_path}"

        unbind '"'
        bind - split-window -v -c "#{pane_current_path}"

        set-window-option -g mode-keys vi
        bind-key -T copy-mode-vi 'v' send -X begin-selection
        bind-key -T copy-mode-vi 'y' send -X copy-selection-and-cancel

        set -g focus-events on
        set -g status-position top
        set -gu default-command
        set -g default-shell "${pkgs.zsh}/bin/zsh"
      '';
      plugins = [
        pkgs.tmuxPlugins.vim-tmux-navigator
        pkgs.tmuxPlugins.resurrect
        {
          plugin = pkgs.tmuxPlugins.continuum;
          extraConfig = ''
            set -g @continuum-restore 'on'
            set -g @continuum-save-interval '10'
          '';
        }
      ];
    };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
