# agenix recipient list, read by the `agenix` CLI ONLY (`agenix -e`, `-r`),
# never by the flake. `nix flake show` will not evaluate this file and nothing
# imports it; it exists so `agenix` knows which public keys each .age file
# under this directory must be encrypted to.
#
# Why the git identity is in here at all: nix/home/shell/git.nix needs a
# user.name/user.email, and this is a public repo. The identity used to sit in
# nix/data/settings.nix as plaintext, which put a real name and address in
# every clone and in the world-readable Nix store. agenix keeps the ciphertext
# in git and decrypts it at *activation* time to a file outside the store.
#
# That timing is the whole design constraint. age decrypts during activation,
# not during evaluation, so a decrypted value can never become a Nix string.
# `user.name = <secret>` is impossible by construction. nix/home/secrets/identity.nix
# therefore does not try: it points git's own `[include] path` at the
# decrypted file and lets git read the identity at runtime. Nothing about the
# identity is ever an eval-time input, which is also why removing it from
# settings.nix did not reintroduce the impurity that file's header describes.
#
# To add a recipient (a second machine, or a rotated key): append its public
# key below, then re-encrypt everything to the new set with
#   nix run github:ryantm/agenix -- -r -i ~/.ssh/id_ed25519
# run from this directory. `-r` rekeys in place; it needs an identity that is
# ALREADY a recipient, so never drop your only key in the same commit that
# adds its replacement.
let
  # DEVIATION FROM THE ORIGINAL DESIGN. The intended recipient was the
  # Bitwarden-vault SSH key, whose public half `dots-keys` exports to
  # ~/.ssh/id_ed25519.pub (nix/home/apps/bitwarden.nix) and whose private half
  # never touches disk (the rbw agent serves it). That key was never provisioned
  # here: ~/.ssh held no private key and no .pub, so agenix activation had no
  # readable identity and could not decrypt git-identity.age. This recipient is
  # therefore a NEW, locally generated ed25519 key: private half on disk at
  # ~/.ssh/id_ed25519 (0600), no passphrase because activation is
  # non-interactive, public half below. It is also the global git
  # user.signingkey (~/.ssh/id_ed25519.pub).
  #
  # Consequences to resolve out of band: `dots-keys` still overwrites
  # ~/.ssh/id_ed25519.pub with the vault key on its next run, so the vault item
  # must be rotated to this key and the new public key uploaded to Codeberg
  # (Settings -> SSH/GPG keys, auth + signing) before that happens; otherwise
  # the vault, the local key, git signing and the age recipient disagree.
  matus = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM2BXRQTwDPogDR7GEWm/jqHD4iUqD13719ro5vPFAEk matus@dots-agenix";
in
{
  "git-identity.age".publicKeys = [ matus ];
}
