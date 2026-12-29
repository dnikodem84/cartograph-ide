# Cartograph IDE base

Build recipe for Cartograph IDE, the editor used by Cartograph.

The editor is built from the open-source [microsoft/vscode](https://github.com/microsoft/vscode) source. The build scripts and patches come from [VSCodium](https://github.com/VSCodium/vscodium). This repository holds the recipe only. Editor source is fetched at build time.

## Origin

- Fork of VSCodium. VSCodium history is kept, and upstream changes arrive by merge.
- Editor source: `microsoft/vscode` at the tag and commit in `upstream/stable.json`.
- Extension gallery: [Open VSX](https://open-vsx.org).
- VSCodium telemetry patches are applied unchanged.

Cartograph IDE is not affiliated with Microsoft or with the VSCodium project.

## Changes from VSCodium

| Area | Change |
| --- | --- |
| Product values | Names, identifiers, URLs and versions are read from `product.settings` |
| Artwork | Icons and wordmark in `src/stable` |
| Interface | Startup splash, About dialog, Welcome entry, sign-in wording in `branding/` and `prepare_vscode.sh` |
| Extensions | One built-in extension, `cartograph-bootstrap`, in `src/stable/extensions` |
| Gallery | Publishers listed in `GALLERY_EXCLUDED_PUBLISHERS` are hidden: `patches/user/00-gallery-exclude-publishers.patch` |
| Defaults | Workspace trust off, startup editor none, Extensions view unpinned |
| Workflows | `build-macos.yml`, `build-linux.yml`, `build-windows.yml` replace VSCodium CI workflows |

## Product settings

`product.settings` holds one `NAME=value` per line. Workflows append the file to the job environment. `dev/build.sh` exports the same lines.

| Setting | Purpose |
| --- | --- |
| `APP_NAME`, `APP_NAME_LONG` | Short and long product names |
| `BETA` | `yes` appends `BETA` to the long name |
| `PRODUCT_VERSION` | Version in About, bundle, packages, installers and asset file names |
| `BINARY_NAME` | Command name and URL scheme |
| `BUNDLE_IDENTIFIER` | macOS bundle identifier |
| `DATA_FOLDER_NAME` | Folder for extensions and settings in the home folder |
| `WIN32_*` | Windows installer and shell identifiers. Fixed after first release |

The editor version from `upstream/stable.json` stays the internal version. Extensions check compatibility against that value.

## Build

Each workflow starts by hand from the Actions tab and uploads its files as a workflow artifact.

| Workflow | Runner targets | Files |
| --- | --- | --- |
| Build - macOS | arm64 | zip |
| Build - Linux | x64, arm64 | tar.gz, deb, rpm |
| Build - Windows | x64, arm64 | zip, system installer, user installer |

Builds are not signed. The macOS workflow steps are verified on a local machine. The Linux and Windows workflows have not run yet.

Local build steps match the macOS workflow:

```bash
while IFS='=' read -r name value; do export "${name}=${value}"; done < product.settings
export OS_NAME=osx VSCODE_ARCH=arm64 CI_BUILD=no SHOULD_BUILD=yes
export GH_REPO_PATH=owner/repository ASSETS_REPOSITORY=owner/repository ORG_NAME=owner
. get_repo.sh
./build.sh
./prepare_assets.sh
```

Requirements: Node.js at the version in `.nvmrc`, Rust, Python 3, `jq`, `git`.

## Licence

[MIT](LICENSE). Licence and third-party notices from VSCodium and `microsoft/vscode` are kept.
