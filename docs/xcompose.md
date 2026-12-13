# XCompose

Tap **Right Ctrl**, then type the sequence. For example, tap Right Ctrl, apostrophe, and `e` to enter `é`. Use Left Ctrl for ordinary Ctrl shortcuts.

## Add a public sequence

Edit [XCompose](../modules/components/desktop/input/xcompose/XCompose) and keep `include "%L"` first so the standard sequences still work.

```text
<Multi_key> <z> <z> : "custom text"
<Multi_key> <z> <m> : "→"
```

`<Multi_key>` is the Compose key. Each following name is an XKB keysym, such as `<space>`, `<minus>`, or `<apostrophe>`. Use a distinctive prefix and avoid making a complete sequence the prefix of another one. Rebuild and log in again so apps load the system Compose file. See the [XCompose format reference](https://man.archlinux.org/man/Compose.5).

## Add private sequences with SOPS and age

NixOS exports `XCOMPOSEFILE=/etc/xdg/nixc/XCompose` for the whole session. When a host sets `nixc.xcompose.encryptedFile`, the system file includes `/run/secrets/xcompose`. sops-nix decrypts that file at runtime with mode `0400` and owner `paarth`. Git and the Nix store contain only ciphertext for those entries.

1. Create an editor identity once, on the machine where you edit the encrypted file. Skip generation if you already have an age identity there. The desktop module installs `age` and `sops` after a rebuild.

   ```sh
   install -d -m 0700 "$HOME/.config/sops/age"
   age-keygen -o "$HOME/.config/sops/age/keys.txt"
   age-keygen -y "$HOME/.config/sops/age/keys.txt"
   ```

2. On each host that should load the file, generate a separate root-owned age identity and get its public recipient. Reuse the identity if it already exists.

   ```sh
   sudo install -d -m 0700 /var/lib/sops-nix
   sudo "$(command -v age-keygen)" -o /var/lib/sops-nix/key.txt
   sudo "$(command -v age-keygen)" -y /var/lib/sops-nix/key.txt
   ```

3. Add a creation rule to `.sops.yaml` at the repo root. Replace the placeholders with the **public** recipients from the first two steps. To share a file between Yoga and Legion, add Legion's public recipient to this rule as well.

   ```yaml
   creation_rules:
     - path_regex: ^secrets/xcompose\.sops$
       key_groups:
         - age:
             - age1_EDITOR_PUBLIC_RECIPIENT
             - age1_YOGA_PUBLIC_RECIPIENT
   ```

4. From the repo root, open the encrypted file in SOPS. Replace the starter contents with XCompose rules as above. The public file already includes the locale defaults.

   ```sh
   mkdir -p secrets
   TMPDIR="${XDG_RUNTIME_DIR:?Run from your logged-in session}" \
     EDITOR='nvim -u NONE -n -i NONE' \
     sops edit --input-type binary --output-type binary secrets/xcompose.sops
   ```

5. In `modules/machines/yoga/configuration.nix`, inside `flake.nixosModules.yogaConfiguration`, add the line below. Add the same line to Legion's host configuration if its recipient is included.

   ```nix
   nixc.xcompose.encryptedFile = ../../../secrets/xcompose.sops;
   ```

   Stage `.sops.yaml` and `secrets/xcompose.sops` so the Git flake sees them. Rebuild and log in again. Later edits use the same `sops edit` command. After a rebuild, restart apps that already loaded the Compose table.

Keep the private age keys out of the repository. Use private entries for text such as names and addresses. Compose-aware apps can read the decrypted table and insert the text into whatever field has focus, so use a password manager for passwords and tokens. See [sops-nix binary secrets](https://github.com/Mic92/sops-nix#binary).
