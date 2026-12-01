# Linux user administration

Run these commands from the project directory, or omit `./` after installing them. Run the sudo report as root. The other listings work as an ordinary user.

| Command | What it shows |
| --- | --- |
| `./la-list-user.sh` | Username, UID, home directory and shell for accounts within the regular user range defined by `UID_MIN` and `UID_MAX` in `/etc/login.defs`. |
| `./la-list-user.sh --all` | The same columns for every account listed by `getent passwd`, including root and service accounts. |
| `./la-list-sudo-users.sh` | Lists accounts with sudo access on this host and their allowed commands. Lookup errors are reported on standard error. |
| `./la-list-logged-in-users.sh` | One row per login session reported by `who`. A user with multiple sessions can appear more than once. |

## Create a local user

Run `sudo ./la-create-user.sh USERNAME` from the project directory. Choose 1 to create the account and set its password at the `passwd` prompt, or 2 to create it with password login locked. Both choices request a home directory in the system's configured location. Press Enter to cancel before creating the account.

You can set a password later with `sudo passwd -- USERNAME`, including if you cancelled the password prompt after creating the account.

## Create a local sudo user with an SSH key

Run `sudo ./la-create-sudo-user.sh USERNAME` on a system where the `sudo` group grants administrative access. Paste one OpenSSH public key (the line from the user's `.pub` file), check the displayed fingerprint, then choose 1 to set an account password or 2 to leave password login locked. Press Enter at the menu to cancel.

You can also pass the full public key line as the second argument. Quote it so the key type, key data, and optional comment stay together. For example, to read the line from a file, run `sudo ./la-create-sudo-user.sh anna "$(cat ~/.ssh/id_ed25519.pub)"`.

The command creates a new home directory, writes the key to `~/.ssh/authorized_keys`, and adds the account to the `sudo` group. Both choices use the host's existing sudo policy. If sudo requires the user's password, an account created with option 2 needs a password set with `sudo passwd -- USERNAME` before it can use sudo. SSH key login requires a running SSH server configured to accept the key and account.

## Delete a local user

Run `sudo ./la-delete-user.sh USERNAME` from the project directory, replacing `USERNAME` with the account name. If you are already root, omit `sudo`. Check the displayed username before choosing an option.

1. Delete the account and keep its home directory (`userdel`).
2. Delete the account, its home directory and its local mail spool (`userdel -r`).

Press Enter at the menu to cancel. Selecting 1 or 2 runs the chosen command immediately.

## Install or update for your user

With Git installed, run the same command for the first installation and for updates:

```sh
(repo="$HOME/linux-admin-simplified"; if [ -e "$repo/.git" ]; then git -C "$repo" pull --ff-only; else git clone https://github.com/diversen7/linux-admin-simplified.git "$repo"; fi && "$repo/setup/install.sh")
```

The first run clones the project into `~/linux-admin-simplified`. Later runs update that checkout from its configured upstream. The installer runs only after Git succeeds.

Run the installer as the user who will use the commands. It creates `~/bin` if needed and copies every top-level `.sh` command there with executable permissions. Run it again to update the installed copies. Files in `~/bin` with matching names are replaced.

The installer adds a PATH entry to `~/.profile`. For Bash it uses an existing `~/.bash_profile` or `~/.bash_login` first, in that order. For Zsh it uses `.zprofile` in `$ZDOTDIR` or your home directory. The entry checks whether `~/bin` is already on PATH.

Log in again, or run the following in your current Bash, Zsh or POSIX shell to use the commands immediately:

```sh
export PATH="$HOME/bin:$PATH"
la-list-user.sh
```

## Standard Linux commands

List account names, one per line, including system accounts:

```sh
getent passwd | cut -d: -f1
```

The colon separates fields. The first field (`-f1`) contains the username.

Show current login sessions:

```sh
who
```

Show login sessions with idle time and current activity:

```sh
w
```
