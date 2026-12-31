# dotfiles

Personal dotfiles, the scripts that deploy them, and other helper scripts.

## Installation

Set `DOTFILES_PATH` to the directory where the dotfiles should be stored:

```shell
export DOTFILES_PATH="${HOME}/.dotfiles"
```

Then install them:

```shell
curl -fsSL https://raw.githubusercontent.com/mmugi/dotfiles/HEAD/install.sh | sh
```

The script downloads this repository to `DOTFILES_PATH` if it does not exist, then creates symlinks in your home directory to the files under `configs/`. Missing intermediate directories are created with permission `700`. Empty directories are not created.

Every destination is checked before anything is deployed. If another file or symlink already exists at a destination, the script reports it and stops without changing your files.

To check what would be installed first, use `--dry-run`. See [Options](#options).

Keep `DOTFILES_PATH` exported in your shell configuration. `uninstall.sh` and the scripts under `scripts/` fail when it is not set.

### Installing Specific Packages

By default, `install.sh` installs the configuration files of every package. To install only those of specific packages, pass the package names, which are the directory names under `configs/`:

```shell
"${DOTFILES_PATH}/install.sh" nvim tmux
```

When running the script with `curl`, add the names after `sh -s --`:

```shell
curl -fsSL https://raw.githubusercontent.com/mmugi/dotfiles/HEAD/install.sh | sh -s -- nvim tmux
```

The names are not remembered, so running it again without them installs everything.

### Ignoring Configuration Files

List the paths to skip in `.dotignore` in your dotfiles directory:

```plaintext
# vim
.vimrc

.config/git/ignore

# everything under this directory
.config/nvim/
```

Each line is a literal prefix of the path relative to your home directory. `.` and `*` have no special meaning. Because `.vim` also matches `.vimrc`, end directory paths with `/`.

Blank lines and lines starting with `#` are ignored.

### Enabling Configuration Files

Some deployed configuration files are not loaded automatically. They take effect only once the tool's main configuration file includes them. To use one, run its target below from the repository root to add that include:

| Target | Appends to |
| --- | --- |
| `make shell-enable TARGET_SHELL=bash` | `~/.bashrc` |
| `make shell-enable TARGET_SHELL=zsh` | `~/.zshrc` |
| `make git-enable` | The global git config, usually `~/.gitconfig` |

## Uninstallation

To remove the installed dotfiles:

```shell
"${DOTFILES_PATH}/uninstall.sh"
```

This removes the symlinks that the install process created, along with any directories left empty afterwards. The configuration files themselves are stored in this repository and are not deleted.

`uninstall.sh` takes no package names and covers every package. It also uses the ignore list, so uninstall a file before adding it to the list.

Uninstall with the same `DOTFILES_PATH` that was used to install. If this repository has moved, the old links are reported instead of removed.

Files and symlinks that this repository does not own are not changed and are reported with a warning.

## Options

Both `install.sh` and `uninstall.sh` take the same options:

| Option | Description |
| --- | --- |
| `-n`, `--dry-run` | Report what would be installed or removed, without doing it. |
| `-v`, `--verbose` | Also report the paths that were not changed, and why. |
| `-h`, `--help` | Show usage. |

## Environment Variables

| Variable | Description |
| --- | --- |
| `DOTFILES_PATH` | Location of the dotfiles. Required. |
| `DOTFILES_BRANCH` | Branch to download. Defaults to the repository's default branch. Only used when the repository has not been downloaded yet. |
| `DOTFILES_IGNOREFILE` | Location of the ignore list. Defaults to `${DOTFILES_PATH}/.dotignore`. |

## Configuration Layout

Configuration files are stored under `configs/`, one directory per package. Within a package, files are laid out exactly as they should appear relative to your home directory:

```plaintext
configs
├── git
│   └── .config
│       └── git
│           └── config.dotfiles
└── vim
    └── .vimrc
```

## Other Scripts

The scripts under `scripts/` are for tasks other than deployment. Run them through `make`. To list the available targets:

```shell
cd "$DOTFILES_PATH" && make help
```
