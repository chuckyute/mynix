{ pkgs, ... }:
let
  # Zips the given files into archive_<timestamp>.zip in the current directory.
  # Kept as a script because yazi expands `%` placeholders (e.g. `%s`, `%d`) in
  # shell commands, which would mangle a `date +%Y...` format written inline.
  zipSelected = pkgs.writeShellScript "yazi-zip-selected" ''
    set -eu
    [ "$#" -gt 0 ] || exit 0
    files=()
    for f in "$@"; do
      files+=("$(${pkgs.coreutils}/bin/realpath --relative-to="$PWD" "$f")")
    done
    ${pkgs.zip}/bin/zip -r "archive_$(${pkgs.coreutils}/bin/date +%Y%m%d_%H%M%S).zip" "''${files[@]}"
  '';
in
{
  home.packages = with pkgs; [
    p7zip
    mediainfo # used by the mediainfo.yazi previewer below
  ];

  programs.yazi = {
    enable = true;
    enableBashIntegration = true;

    plugins = {
      inherit (pkgs.yaziPlugins) mediainfo;
    };

    settings = {
      mgr = {
        show_hidden = true;
        title_format = "yazi";
      };

      which = {
        sort_by = "key";
      };

      # mediainfo.yazi: preview pane shows the image/cover AND its metadata.
      # It replaces the built-in image/video previewers (it uses them internally).
      plugin =
        let
          mediaRules = [
            {
              mime = "{audio,video,image}/*";
              run = "mediainfo";
            }
          ];
        in
        {
          prepend_preloaders = mediaRules;
          prepend_previewers = mediaRules;
        };

      opener = {
        edit = [
          {
            run = "nvim %s";
            block = true;
            desc = "Edit with nvim";
          }
        ];
      };
      # Archive extraction uses Yazi's built-in extractor (`ya pub extract`), configured
      # via opener.extract by default. Yazi's own default archive rule maps to
      # `use = [ "extract", "reveal" ]`, which pops up a picker since there are two
      # openers. These prepend_rules take priority (first match wins) and only offer
      # "extract" so Enter extracts immediately with no prompt.
      open = {
        prepend_rules = [
          {
            url = "*.zip";
            use = [ "extract" ];
          }
          {
            url = "*.tar.gz";
            use = [ "extract" ];
          }
          {
            url = "*.tgz";
            use = [ "extract" ];
          }
          {
            url = "*.tar.xz";
            use = [ "extract" ];
          }
          {
            url = "*.7z";
            use = [ "extract" ];
          }
          {
            url = "*.rar";
            use = [ "extract" ];
          }
        ];
      };
    };

    keymap = {
      mgr.keymap = [
        {
          on = [ "j" ];
          run = "arrow next";
          desc = "Move down";
        }
        {
          on = [ "k" ];
          run = "arrow prev";
          desc = "Move up";
        }
        {
          on = [ "h" ];
          run = "leave";
          desc = "Go back/up directory";
        }
        {
          on = [ "l" ];
          run = "enter";
          desc = "Enter directory/open file";
        }
        {
          on = [ "<Esc>" ];
          run = "escape";
          desc = "Escape";
        }
        {
          on = [
            "g"
            "g"
          ];
          run = "arrow top";
          desc = "Go to top";
        }
        {
          on = [ "G" ];
          run = "arrow bot";
          desc = "Go to bottom";
        }
        {
          on = [ "H" ];
          run = "back";
          desc = "Go back (history)";
        }
        {
          on = [ "L" ];
          run = "forward";
          desc = "Go forward (history)";
        }
        {
          on = [ "v" ];
          run = "visual_mode";
          desc = "Enter visual mode";
        }
        {
          on = [ "V" ];
          run = "visual_mode --unset";
          desc = "Exit visual mode unset";
        }
        # Preview navigation
        {
          on = [ "K" ];
          run = "seek -5";
          desc = "Scroll preview up";
        }
        {
          on = [ "J" ];
          run = "seek 5";
          desc = "Scroll preview down";
        }
        # Search operations
        {
          on = [ "/" ];
          run = "find";
          desc = "Find files (incremental)";
        }
        {
          on = [ "f" ];
          run = "filter";
          desc = "Filter files";
        }
        {
          on = [
            "s"
            "f"
          ];
          run = "plugin fzf";
          desc = "Search files with fzf";
        }
        {
          on = [
            "s"
            "g"
          ];
          run = "search --via=rg";
          desc = "Search content (ripgrep)";
        }
        # File operations
        {
          on = [ "i" ];
          run = "create";
          desc = "Create file/directory";
        }
        {
          on = [
            "c"
            "n"
          ];
          run = "rename";
          desc = "Rename file";
        }
        {
          on = [
            "c"
            "z"
          ];
          run = "shell '${zipSelected} %s'";
          desc = "Zip selected files";
        }
        # Vim-like yank operations
        {
          on = [
            "y"
            "y"
          ];
          run = "yank";
          desc = "Yank (copy) files";
        }
        {
          on = [
            "y"
            "p"
          ];
          run = "copy path";
          desc = "Copy file path";
        }
        {
          on = [
            "y"
            "d"
          ];
          run = "copy dirpath";
          desc = "Copy directory path";
        }
        {
          on = [
            "y"
            "f"
          ];
          run = "copy filename";
          desc = "Copy file name";
        }
        {
          on = [ "x" ];
          run = "yank --cut";
          desc = "Cut files";
        }
        # Paste operations
        {
          on = [ "p" ];
          run = "paste";
          desc = "Paste files";
        }
        {
          on = [ "P" ];
          run = "paste --force";
          desc = "Paste (overwrite)";
        }
        # tab operations
        {
          on = [
            "t"
            "n"
          ];
          run = "tab_create";
          desc = "New tab";
        }
        {
          on = [
            "t"
            "q"
          ];
          run = "tab_close";
          desc = "Close tab";
        }
        {
          on = [ "<Tab>" ];
          run = "tab_switch --relative 1";
          desc = "Next tab";
        }
        {
          on = [ "<BackTab>" ];
          run = "tab_switch --relative -1";
          desc = "Prev tab";
        }
        {
          on = [
            "t"
            "1"
          ];
          run = "tab_switch 0";
          desc = "Switch to tab 1";
        }
        {
          on = [
            "t"
            "2"
          ];
          run = "tab_switch 1";
          desc = "Switch to tab 2";
        }
        {
          on = [
            "t"
            "3"
          ];
          run = "tab_switch 2";
          desc = "Switch to tab 3";
        }
        {
          on = [
            "t"
            "4"
          ];
          run = "tab_switch 3";
          desc = "Switch to tab 4";
        }
        {
          on = [
            "t"
            "5"
          ];
          run = "tab_switch 4";
          desc = "Switch to tab 5";
        }
        {
          on = [
            "t"
            "6"
          ];
          run = "tab_switch 5";
          desc = "Switch to tab 6";
        }
        {
          on = [
            "t"
            "7"
          ];
          run = "tab_switch 6";
          desc = "Switch to tab 7";
        }
        {
          on = [
            "t"
            "8"
          ];
          run = "tab_switch 7";
          desc = "Switch to tab 8";
        }
        {
          on = [
            "t"
            "9"
          ];
          run = "tab_switch 8";
          desc = "Switch to tab 9";
        }
        {
          on = [ "<Space>" ];
          run = [
            "toggle"
            "arrow next"
          ];
          desc = "Toggle select & next";
        }
        {
          on = [ "d" ];
          run = "remove";
          desc = "Delete (to trash)";
        }
        {
          on = [ "D" ];
          run = "remove --permanently";
          desc = "Delete permanently";
        }
        {
          on = [ ";" ];
          run = "shell --interactive";
          desc = "run shell command";
        }
        {
          on = [ ":" ];
          run = "shell --block --interactive";
          desc = "run shell command (block until finished)";
        }
        {
          on = [ "<Enter>" ];
          run = "open";
          desc = "Open file";
        }
        {
          on = [ "q" ];
          run = "quit";
          desc = "Quit yazi";
        }
        {
          on = [ "?" ];
          run = "which --global";
          desc = "Show help";
        }
      ];
    };
  };
}
