## chikoo-skills

Agentic setup CLI for multi-assistant workflows.

## Release and Publishing

Tag-based releases are handled by `.github/workflows/release.yml`.

### 1) Create a release

```bash
git tag v0.1.0
git push origin v0.1.0
```

The workflow builds:
- `dist/chikoo-skills_<version>_linux_amd64.tar.gz`
- `dist/chikoo-skills_<version>_darwin_amd64.tar.gz`
- `dist/chikoo-skills_<version>_darwin_arm64.tar.gz`
- `dist/chikoo-skills_<version>_all.deb`
- `dist/checksums.txt`

### 2) Configure GitHub Actions variables/secrets

Required for Homebrew tap update:
- `vars.HOMEBREW_TAP_REPO` (example: `chikoo-skills/homebrew-tap`)
- `secrets.HOMEBREW_TAP_TOKEN` (token with push access to tap repo)

Optional for APT publish via Cloudsmith:
- `vars.CLOUDSMITH_REPO` (example: `org/repo`)
- `secrets.CLOUDSMITH_API_KEY`

Optional for free APT publish via GitHub Pages:
- `vars.APT_PAGES_ENABLED=true`
- Enable Pages for this repo (Settings -> Pages -> Source: GitHub Actions)

## Install Surfaces

### Homebrew

```bash
brew tap chikoo-skills/tap
brew install chikoo-skills
```

### PowerShell (`irm`)

Host `scripts/install.ps1` at your install URL (example: `https://get.chikoo.dev/install.ps1`):

```powershell
irm https://get.chikoo.dev/install.ps1 | iex
```

### Linux shell installer

Host `scripts/install.sh` at your install URL:

```bash
curl -fsSL https://get.chikoo.dev/install.sh | bash
```

### APT

Two APT publishing options are supported:

1. Cloudsmith (optional, paid/free-tier): enabled with `CLOUDSMITH_*` vars/secrets.
2. GitHub Pages (free): enabled with `APT_PAGES_ENABLED=true`.

For GitHub Pages APT repo:

```bash
echo "deb [trusted=yes] https://chikoo-skills.github.io/chikoo-skills stable main" | sudo tee /etc/apt/sources.list.d/chikoo-skills.list
sudo apt update
sudo apt install chikoo-skills
```

## Maintainer Scripts

- `scripts/release-package.sh`: build tarballs, `.deb`, and checksums.
- `scripts/update-homebrew-formula.sh`: update formula in separate tap repo using release checksums.
- `scripts/publish-apt-pages.sh`: build a static APT repository for GitHub Pages.
- `scripts/setup-branch-protection.sh`: apply GitHub branch protection via `gh api`.

## Branch Protection

Protect `main` with PR-only merges, 1 required review, linear history, no force-push, and no delete:

```bash
chmod +x scripts/setup-branch-protection.sh
scripts/setup-branch-protection.sh main
```

Optionally target another repo:

```bash
REPO=owner/repo scripts/setup-branch-protection.sh main
```
