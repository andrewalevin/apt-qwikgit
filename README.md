# QwikGit — APT Repository

APT repository for [QwikGit Core](https://github.com/andrewalevin/qwikgit-core), a lightweight Bash-based Git automation CLI.

## Installation

Add the repository signing key:

```bash
curl -fsSL https://andrewalevin.github.io/apt-qwikgit/key.gpg \
  | sudo gpg --dearmor -o /usr/share/keyrings/apt-qwikgit.gpg
```

Add the repository:

```bash
echo "deb [signed-by=/usr/share/keyrings/apt-qwikgit.gpg] https://andrewalevin.github.io/apt-qwikgit stable main" \
  | sudo tee /etc/apt/sources.list.d/qwikgit.list
```

Install QwikGit:

```bash
sudo apt update
sudo apt install qwikgit
```

The package is architecture-independent and is indexed for `amd64`, `arm64`, and `armhf` systems.

## Usage

```bash
qwikgit
qwikgit commit "Update README"
qwikgit tag
qwikgit release
```

The `qw` command is also installed as a short alias for `qwikgit`.

To create optional numbered shortcuts (`12`, `23`, and `34`), run:

```bash
qwikgit-magic-setup
```

The setup script installs these commands under `~/.local/bin`. Add that directory to your `PATH` if it is not already present.

GitHub CLI (`gh`) is optional and is required only for creating GitHub Releases:

```bash
sudo apt install gh
gh auth login
```

## Automatic publishing

This repository receives a `publish-apt` repository dispatch from
[qwikgit-core](https://github.com/andrewalevin/qwikgit-core) whenever a stable
GitHub Release is published.

The workflow downloads the tagged source archive, builds an architecture-independent
`.deb` package, generates APT package indexes, signs repository metadata, and
deploys the repository using GitHub Pages.

## Repository secrets

Configure these Actions secrets in this repository:

- `APT_GPG_PRIVATE_KEY` — ASCII-armored private GPG key used to sign repository metadata.
- `APT_GPG_PASSPHRASE` — passphrase for the key; set to an empty value if the key has no passphrase.

Configure this Actions secret in `qwikgit-core`:

- `APT_REPO_TOKEN` — fine-grained personal access token with **Contents: read and write** access to this repository. It is used only to send the repository dispatch event.

In this repository, enable **Settings → Pages → Build and deployment → Source → GitHub Actions**.

## Links

- [QwikGit Core](https://github.com/andrewalevin/qwikgit-core)
- [Core Releases](https://github.com/andrewalevin/qwikgit-core/releases)
- [APT Repository](https://andrewalevin.github.io/apt-qwikgit)

## License

MIT License.

