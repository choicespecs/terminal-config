# macOS Terminal config

A dark Catppuccin Mocha profile for Apple Terminal and a two-line Starship
prompt for zsh. The top line shows your folder, Git branch and status, and
the duration of commands that took at least two seconds. A cyan folder badge and a separate **RUN** label make each prompt easy to
spot in the scrollback. The label turns red after a failed command, and zsh
shows the command in bold cyan while you type. Output retains its own colors.

## Install

```sh
git clone https://github.com/choicespecs/terminal-config.git
cd terminal-config
./install.sh
./apply-terminal.sh
```

Homebrew installs Starship if it is missing. The script backs up your
existing zsh startup file before adding the prompt. To refresh the prompt
after pulling changes, rerun `./install.sh`.

Run `./apply-terminal.sh` from Apple Terminal to apply the theme to that
tab and make it the default for new tabs. If macOS prompts for permission
to control Terminal, allow it to apply the profile. Open a new tab or run
`exec zsh -l` to load the Starship prompt in the current tab. Font and size
are adjustable in the profile's **Text** tab in **Terminal → Settings → Profiles**.

The Terminal profile comes from [Catppuccin for Terminal.app](https://github.com/catppuccin/Terminal.app/tree/671f4e176c6223e66995a1d30d7ddd4e736721af)
and is distributed under the included [MIT license](LICENSE-Catppuccin).
The prompt uses [Starship](https://starship.rs/).
