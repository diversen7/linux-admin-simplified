# Linux user administration

Shell commands for listing, creating and deleting Linux user accounts. Run the examples from the project directory. Replace `anna` with the account name you want to use.

## Commands

Show the username, UID, home directory and shell for each regular user.

    ./la-list-user.sh

Include root and system accounts in the listing.

    ./la-list-user.sh --all

Show one row per active login session reported by `who`.

    ./la-list-logged-in-users.sh

Show which accounts have sudo access and which commands they may run.

    sudo ./la-list-sudo-users.sh

Create a local user with a home directory.

    sudo ./la-create-user.sh anna

Create a user with a home directory, an SSH key and sudo group membership.

    sudo ./la-create-sudo-user.sh anna

Grant an existing user passwordless sudo for all commands on this host.

    sudo ./la-enable-passwordless-sudo.sh anna

Delete a local account and choose whether to keep its home directory.

    sudo ./la-delete-user.sh anna

## Create a user

Both creation commands set `/bin/bash` as the new user's login shell. Choose **1** to set an account password, **2** to leave password login locked, or press **Enter** to cancel before creating the account. To set a password later, run `sudo passwd -- anna`.

### Supply an SSH key for a sudo user

Use this command on hosts where the `sudo` group grants administrative access. To read the public key from a file, run:

```sh
sudo ./la-create-sudo-user.sh anna "$(cat ~/.ssh/id_ed25519.pub)"
```

You can also pass the full public key line in single quotes, including its optional comment. Omit the second argument to paste the key at the prompt.

Check the displayed fingerprint before choosing a menu option. The script writes the key to the new user's `~/.ssh/authorized_keys`. Key login requires an SSH server that accepts the key and account. To allow sudo for this account without setting a password, run the passwordless sudo command above.

### Passwordless sudo

The command installs a user-specific rule on hosts that include `/etc/sudoers.d` in their sudoers policy. For `anna`, it creates `/etc/sudoers.d/anna` and aborts if that path already exists. The rule grants full administrative access, including to users outside the `sudo` group. To revoke this grant, delete the file as root. Remove it when retiring the account so a future user with the same name does not inherit it.

## Delete a user

Check the username shown by `la-delete-user.sh` before choosing. Both numbered options take effect immediately.

- **1** deletes the account and keeps its home directory.
- **2** also removes the home directory and local mail spool.
- **Enter** cancels.

## Install or update

### System installation

From the project directory, install the commands for all users:

    sudo ./setup/install.sh

This installs root-owned copies in `/usr/local/bin`. On hosts where sudo searches that directory, including standard Ubuntu installations, run the report directly:

    sudo la-list-sudo-users.sh

After updating the checkout, rerun the system installer to refresh these copies.

To clone into `~/linux-admin-simplified` or update an installation there, use the same command for both:

```sh
(
    repo="$HOME/linux-admin-simplified"
    if [ -e "$repo/.git" ]; then
        git -C "$repo" pull --ff-only
    else
        git clone https://github.com/diversen7/linux-admin-simplified.git "$repo"
    fi && sudo "$repo/setup/install.sh"
)
```

### Personal installation

Run `./setup/install.sh --user` as your regular user. The installer copies the commands into `~/bin`, replaces installed copies with matching names, and adds `~/bin` to your login shell's PATH via its profile. Log in again or run `export PATH="$HOME/bin:$PATH"` in the current shell. Type `la-` and press Tab to complete a command name. For installed commands that require root, use the full path, for example `sudo "$HOME/bin/la-list-sudo-users.sh"`.

## Standard Linux commands

List account names, one per line, including system accounts.

    getent passwd | cut -d: -f1

Show current login sessions.

    who

Show sessions with idle time and current activity.

    w
