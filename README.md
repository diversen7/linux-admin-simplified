# Linux user administration

Shell commands for listing, creating and deleting Linux user accounts. Run the examples from the project directory. Replace `anna` with the account name you want to use.

## Commands

| Command | Purpose |
| --- | --- |
| `./la-list-user.sh` | Show username, UID, home directory and shell for regular users (the UID range in `/etc/login.defs`). |
| `./la-list-user.sh --all` | Include root and system accounts in the listing. |
| `./la-list-logged-in-users.sh` | Show one row per active login session reported by `who`. |
| `sudo ./la-list-sudo-users.sh` | Show which accounts have sudo access and which commands they may run. |
| `sudo ./la-create-user.sh anna` | Create a local user with a home directory. |
| `sudo ./la-create-sudo-user.sh anna` | Create a local user with a home directory, an SSH key and membership in the `sudo` group. |
| `sudo ./la-delete-user.sh anna` | Delete a local account and choose whether to keep its home directory. |

## Create a user

Both creation commands offer the same menu. Choose **1** to set an account password, **2** to leave password login locked, or press **Enter** to cancel before creating the account. To set a password later, run `sudo passwd -- anna`.

### Supply an SSH key for a sudo user

Use this command on hosts where the `sudo` group grants administrative access. To read the public key from a file, run:

```sh
sudo ./la-create-sudo-user.sh anna "$(cat ~/.ssh/id_ed25519.pub)"
```

You can also pass the full public key line in single quotes, including its optional comment. Omit the second argument to paste the key at the prompt.

Check the displayed fingerprint before choosing a menu option. The script writes the key to the new user's `~/.ssh/authorized_keys`. Key login requires an SSH server that accepts the key and account. If the host's sudo policy requires a password, a user created with option **2** needs a password before they can use sudo.

## Delete a user

Check the username shown by `la-delete-user.sh` before choosing. Both numbered options take effect immediately.

- **1** deletes the account and keeps its home directory.
- **2** also removes the home directory and local mail spool.
- **Enter** cancels.

## Install or update

From an existing checkout, run `./setup/install.sh` as your regular user. To clone into `~/linux-admin-simplified` or update an installation there, use the same command for both:

```sh
(
    repo="$HOME/linux-admin-simplified"
    if [ -e "$repo/.git" ]; then
        git -C "$repo" pull --ff-only
    else
        git clone https://github.com/diversen7/linux-admin-simplified.git "$repo"
    fi && "$repo/setup/install.sh"
)
```

The installer copies the commands into `~/bin`, replaces installed copies with matching names, and adds `~/bin` to your login shell's PATH via its profile. Log in again or run `export PATH="$HOME/bin:$PATH"` in the current shell. Type `la-` and press Tab to complete a command name. For installed commands that require root, use the full path, for example `sudo "$HOME/bin/la-list-sudo-users.sh"`.

## Standard Linux commands

| Command | Purpose |
| --- | --- |
| `getent passwd \| cut -d: -f1` | List account names, one per line, including system accounts. |
| `who` | Show current login sessions. |
| `w` | Show sessions with idle time and current activity. |
