#!/usr/bin/env bash
# shellcheck disable=SC1091,2154

set -e

if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
  cp -rp src/insider/* vscode/
else
  cp -rp src/stable/* vscode/
fi

cp -f LICENSE vscode/LICENSE.txt

cd vscode || { echo "'vscode' dir not found"; exit 1; }

{ set +x; } 2>/dev/null

# {{{ product.json
cp product.json{,.bak}

setpath() {
  local jsonTmp
  { set +x; } 2>/dev/null
  jsonTmp=$( jq --arg 'value' "${3}" "setpath(path(.${2}); \$value)" "${1}.json" )
  echo "${jsonTmp}" > "${1}.json"
  set -x
}

setpath_json() {
  local jsonTmp
  { set +x; } 2>/dev/null
  jsonTmp=$( jq --argjson 'value' "${3}" "setpath(path(.${2}); \$value)" "${1}.json" )
  echo "${jsonTmp}" > "${1}.json"
  set -x
}

setpath "product" "checksumFailMoreInfoUrl" "https://go.microsoft.com/fwlink/?LinkId=828886"
setpath "product" "documentationUrl" "https://go.microsoft.com/fwlink/?LinkID=533484#vscode"
setpath_json "product" "extensionsGallery" '{"serviceUrl": "https://open-vsx.org/vscode/gallery", "itemUrl": "https://open-vsx.org/vscode/item", "latestUrlTemplate": "https://open-vsx.org/vscode/gallery/{publisher}/{name}/latest", "controlUrl": "https://raw.githubusercontent.com/EclipseFdn/publish-extensions/refs/heads/master/extension-control/extensions.json"}'

setpath "product" "introductoryVideosUrl" "https://go.microsoft.com/fwlink/?linkid=832146"
setpath "product" "keyboardShortcutsUrlLinux" "https://go.microsoft.com/fwlink/?linkid=832144"
setpath "product" "keyboardShortcutsUrlMac" "https://go.microsoft.com/fwlink/?linkid=832143"
setpath "product" "keyboardShortcutsUrlWin" "https://go.microsoft.com/fwlink/?linkid=832145"
setpath "product" "licenseUrl" "https://github.com/${GH_REPO_PATH}/blob/master/LICENSE"
setpath_json "product" "linkProtectionTrustedDomains" "${TRUSTED_DOMAINS}"
setpath "product" "releaseNotesUrl" "https://go.microsoft.com/fwlink/?LinkID=533483#vscode"
setpath "product" "reportIssueUrl" "https://github.com/${GH_REPO_PATH}/issues/new"
setpath "product" "requestFeatureUrl" "https://go.microsoft.com/fwlink/?LinkID=533482"
setpath "product" "tipsAndTricksUrl" "https://go.microsoft.com/fwlink/?linkid=852118"
setpath "product" "twitterUrl" "https://go.microsoft.com/fwlink/?LinkID=533687"

if [[ "${DISABLE_UPDATE}" != "yes" ]]; then
  setpath "product" "updateUrl" "${UPDATE_URL}"

  if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
    setpath "product" "downloadUrl" "https://github.com/VSCodium/vscodium-insiders/releases"
  else
    setpath "product" "downloadUrl" "https://github.com/${ASSETS_REPOSITORY}/releases"
  fi
fi

# if [[ "${OS_NAME}" == "windows" ]]; then
#   setpath_json "product" "win32VersionedUpdate" "true"
# fi

if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
  setpath "product" "nameShort" "VSCodium - Insiders"
  setpath "product" "nameLong" "VSCodium - Insiders"
  setpath "product" "applicationName" "codium-insiders"
  setpath "product" "dataFolderName" ".vscodium-insiders"
  setpath "product" "linuxIconName" "vscodium-insiders"
  setpath "product" "quality" "insider"
  setpath "product" "urlProtocol" "vscodium-insiders"
  setpath "product" "serverApplicationName" "codium-server-insiders"
  setpath "product" "serverDataFolderName" ".vscodium-server-insiders"
  setpath "product" "darwinBundleIdentifier" "com.vscodium.VSCodiumInsiders"
  setpath "product" "win32AppUserModelId" "VSCodium.VSCodiumInsiders"
  setpath "product" "win32DirName" "VSCodium Insiders"
  setpath "product" "win32MutexName" "vscodiuminsiders"
  setpath "product" "win32NameVersion" "VSCodium Insiders"
  setpath "product" "win32RegValueName" "VSCodiumInsiders"
  setpath "product" "win32ShellNameShort" "VSCodium Insiders"
  setpath "product" "win32AppId" "{{EF35BB36-FA7E-4BB9-B7DA-D1E09F2DA9C9}"
  setpath "product" "win32x64AppId" "{{B2E0DDB2-120E-4D34-9F7E-8C688FF839A2}"
  setpath "product" "win32arm64AppId" "{{44721278-64C6-4513-BC45-D48E07830599}"
  setpath "product" "win32UserAppId" "{{ED2E5618-3E7E-4888-BF3C-A6CCC84F586F}"
  setpath "product" "win32x64UserAppId" "{{20F79D0D-A9AC-4220-9A81-CE675FFB6B41}"
  setpath "product" "win32arm64UserAppId" "{{2E362F92-14EA-455A-9ABD-3E656BBBFE71}"
  setpath "product" "tunnelApplicationName" "codium-insiders-tunnel"
  setpath "product" "win32TunnelServiceMutex" "vscodiuminsiders-tunnelservice"
  setpath "product" "win32TunnelMutex" "vscodiuminsiders-tunnel"
  setpath "product" "win32ContextMenu.x64.clsid" "90AAD229-85FD-43A3-B82D-8598A88829CF"
  setpath "product" "win32ContextMenu.arm64.clsid" "7544C31C-BDBF-4DDF-B15E-F73A46D6723D"
else
  setpath "product" "nameShort" "${APP_NAME}"
  if [[ "${BETA}" == "yes" ]]; then
    setpath "product" "nameLong" "${APP_NAME_LONG:-${APP_NAME}} BETA"
  else
    setpath "product" "nameLong" "${APP_NAME_LONG:-${APP_NAME}}"
  fi
  setpath "product" "productVersion" "${PRODUCT_VERSION}"
  setpath "product" "applicationName" "${BINARY_NAME}"
  setpath "product" "dataFolderName" "${DATA_FOLDER_NAME}"
  setpath "product" "sharedDataFolderName" "${DATA_FOLDER_NAME}-shared"
  setpath "product" "linuxDesktopName" "${BUNDLE_IDENTIFIER}"
  setpath "product" "linuxIconName" "${BINARY_NAME}"
  setpath "product" "quality" "stable"
  setpath "product" "urlProtocol" "${BINARY_NAME}"
  setpath "product" "serverApplicationName" "${BINARY_NAME}-server"
  setpath "product" "serverDataFolderName" "${DATA_FOLDER_NAME}-server"
  setpath "product" "darwinBundleIdentifier" "${BUNDLE_IDENTIFIER}"
  setpath "product" "win32AppUserModelId" "${WIN32_APP_USER_MODEL_ID}"
  setpath "product" "win32DirName" "${APP_NAME}"
  setpath "product" "win32MutexName" "${BINARY_NAME}"
  setpath "product" "win32NameVersion" "${APP_NAME_LONG:-${APP_NAME}}"
  setpath "product" "win32RegValueName" "${APP_NAME}"
  setpath "product" "win32ShellNameShort" "${APP_NAME}"
  setpath "product" "win32AppId" "{{${WIN32_APP_ID}}"
  setpath "product" "win32x64AppId" "{{${WIN32_X64_APP_ID}}"
  setpath "product" "win32arm64AppId" "{{${WIN32_ARM64_APP_ID}}"
  setpath "product" "win32UserAppId" "{{${WIN32_USER_APP_ID}}"
  setpath "product" "win32x64UserAppId" "{{${WIN32_X64_USER_APP_ID}}"
  setpath "product" "win32arm64UserAppId" "{{${WIN32_ARM64_USER_APP_ID}}"
  setpath "product" "tunnelApplicationName" "${BINARY_NAME}-tunnel"
  setpath "product" "win32TunnelServiceMutex" "${BINARY_NAME}-tunnelservice"
  setpath "product" "win32TunnelMutex" "${BINARY_NAME}-tunnel"
  setpath "product" "win32ContextMenu.x64.clsid" "${WIN32_CONTEXT_MENU_X64_CLSID}"
  setpath "product" "win32ContextMenu.arm64.clsid" "${WIN32_CONTEXT_MENU_ARM64_CLSID}"
fi

setpath_json "product" "tunnelApplicationConfig" '{}'
setpath_json "product" "galleryExcludedPublishers" "${GALLERY_EXCLUDED_PUBLISHERS}"
setpath_json "product" "trustedExtensionAuthAccess.${AUTH_PROVIDER_ID}" "${AUTH_TRUSTED_EXTENSIONS}"

jsonTmp=$( jq -s '.[0] * .[1]' product.json ../product.json )
echo "${jsonTmp}" > product.json && unset jsonTmp

cat product.json
# }}}

# include common functions
. ../utils.sh

# {{{ apply patches

echo "APP_NAME=\"${APP_NAME}\""
echo "APP_NAME_LC=\"${APP_NAME_LC}\""
echo "ASSETS_REPOSITORY=\"${ASSETS_REPOSITORY}\""
echo "BINARY_NAME=\"${BINARY_NAME}\""
echo "GH_REPO_PATH=\"${GH_REPO_PATH}\""
echo "GLOBAL_DIRNAME=\"${GLOBAL_DIRNAME}\""
echo "ORG_NAME=\"${ORG_NAME}\""
echo "TUNNEL_APP_NAME=\"${TUNNEL_APP_NAME}\""

if [[ "${DISABLE_UPDATE}" == "yes" ]]; then
  apply_patch ../patches/00-update-disable.patch.yet
fi

for file in ../patches/*.json; do
  if [[ -f "${file}" ]]; then
    apply_actions "${file}"
  fi
done

for file in ../patches/*.patch; do
  if [[ -f "${file}" ]]; then
    apply_patch "${file}"
  fi
done

if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
  for file in ../patches/insider/*.patch; do
    if [[ -f "${file}" ]]; then
      apply_patch "${file}"
    fi
  done
fi

if [[ -d "../patches/${OS_NAME}/" ]]; then
  for file in "../patches/${OS_NAME}/"*.patch; do
    if [[ -f "${file}" ]]; then
      apply_patch "${file}"
    fi
  done
fi

for file in ../patches/user/*.patch; do
  if [[ -f "${file}" ]]; then
    apply_patch "${file}"
  fi
done
# }}}

# {{{ replace upstream product name in interface text
grep -rlE 'Visual Studio Code|VS Code|Code - OSS' src/vs extensions --include='*.ts' --include='*.json' --exclude-dir=node_modules --exclude-dir=test --exclude=package-lock.json | while IFS= read -r file; do
  replace "s/Visual Studio Code|VS Code|Code - OSS/${APP_NAME}/g" "${file}"
done

replace 's/"label": "VS Code"/"label": "Default"/' product.json
cat ../branding/gettingStarted.append.css >> src/vs/workbench/contrib/welcomeGettingStarted/browser/media/gettingStarted.css
cat ../branding/editorgroupview.append.css >> src/vs/workbench/browser/parts/editor/media/editorgroupview.css
cat ../branding/style.append.css >> src/vs/workbench/browser/media/style.css
cat ../branding/dialog.append.css >> src/vs/base/browser/ui/dialog/dialog.css
replace "s/if \\(this\\.useCustomDialog\\) \\{/if (this.useCustomDialog || this.productService.nameShort.length > 0) {/" src/vs/workbench/electron-browser/parts/dialogs/dialog.contribution.ts
COMPANY_NAME="${COMPANY_NAME}" perl ../branding/patch-source.pl
replace 's/\\nElectronBuildId: \{4\}//' src/vs/platform/dialogs/electron-browser/dialog.ts
replace 's/"Sign in with \{0\} to use \{1\} \(1\)"/"Sign in with {0}"/' src/vs/workbench/services/authentication/browser/authenticationExtensionsService.ts
replace "s|'default': 'welcomePage'|'default': 'none'|" src/vs/workbench/contrib/welcomeGettingStarted/browser/gettingStarted.contribution.ts
replace "s/this\\.createCompositeBarItem\\(id, name, order, true, true\\)/this.createCompositeBarItem(id, name, order, id !== 'workbench.view.extensions', true)/" src/vs/workbench/browser/parts/compositeBar.ts
replace "s/if \\(!cachedViewContainer\\) \\{/if (!cachedViewContainer \\&\\& viewContainer.id !== 'workbench.view.extensions') {/" src/vs/workbench/browser/parts/paneCompositeBar.ts
perl -0pi -e "s/(\\[WORKSPACE_TRUST_ENABLED\\]: \\{\\s*type: 'boolean',\\s*default: )true/\${1}false/" src/vs/workbench/contrib/workspace/browser/workspace.contribution.ts
replace "s|(VSCODE_LOGO_PATH = ')[^']*'|\\1M20 20H80V80H20Z'|" src/vs/sessions/contrib/aquarium/browser/vscodeLogoPath.ts
# }}}

set -x

# {{{ install dependencies
export ELECTRON_SKIP_BINARY_DOWNLOAD=1
export PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1

if [[ "${OS_NAME}" == "linux" ]]; then
  export VSCODE_SKIP_NODE_VERSION_CHECK=1

  if [[ "${npm_config_arch}" == "arm" ]]; then
    export npm_config_arm_version=7
  fi
elif [[ "${OS_NAME}" == "windows" ]]; then
  if [[ "${npm_config_arch}" == "arm" ]]; then
    export npm_config_arm_version=7
  fi
else
  if [[ "${CI_BUILD}" != "no" ]]; then
    clang++ --version
  fi
fi

node build/npm/preinstall.ts

for i in {1..5}; do # try 5 times
  if [[ "${CI_BUILD}" != "no" && "${OS_NAME}" == "osx" ]]; then
    CXX=clang++ npm ci && break
  else
    npm ci && break
  fi

  if [[ $i == 5 ]]; then
    echo "Npm install failed too many times" >&2
    exit 1
  fi
  echo "Npm install failed $i, trying again..."

  sleep $(( 15 * (i + 1)))
done
# }}}

# package.json
cp package.json{,.bak}

setpath "package" "version" "${RELEASE_VERSION%-insider}"

replace "s|Microsoft Corporation|${COMPANY_NAME}|" package.json
replace "s|--max-old-space-size=8192|--max-old-space-size=${MAX_OLD_SPACE_SIZE}|" package.json

cp resources/server/manifest.json{,.bak}

if [[ "${VSCODE_QUALITY}" == "insider" ]]; then
  setpath "resources/server/manifest" "name" "VSCodium - Insiders"
  setpath "resources/server/manifest" "short_name" "VSCodium - Insiders"
else
  setpath "resources/server/manifest" "name" "${APP_NAME}"
  setpath "resources/server/manifest" "short_name" "${APP_NAME}"
fi

# announcements
replace "s|\\[\\/\\* BUILTIN_ANNOUNCEMENTS \\*\\/\\]|$( tr -d '\n' < ../announcements-builtin.json )|" src/vs/workbench/contrib/welcomeGettingStarted/browser/gettingStarted.ts

../undo_telemetry.sh

replace "s|Microsoft Corporation|${COMPANY_NAME}|" build/lib/electron.ts
replace "s|([0-9]) Microsoft|\\1 ${COMPANY_NAME}|" build/lib/electron.ts
replace "s|productAppName: product.nameLong|productAppName: product.nameShort|" build/lib/electron.ts
replace "s/packageJson\\.version\\)/process.env.PRODUCT_VERSION || packageJson.version)/g" build/gulpfile.vscode.linux.ts
replace "s/Version: pkg\\.version/Version: (process.env.PRODUCT_VERSION || pkg.version)/" build/gulpfile.vscode.win32.ts
replace "s/'(FileVersion|ProductVersion)': packageJson\\.version/'\\1': process.env.PRODUCT_VERSION || packageJson.version/" build/gulpfile.vscode.ts
for file in build/darwin/create-dmg.ts build/darwin/create-universal-app.ts build/darwin/sign.ts; do
  replace "s|product\\.nameLong \\+ '\\.app'|product.nameShort + '.app'|g" "${file}"
done

if [[ "${OS_NAME}" == "linux" ]]; then
  # microsoft adds their apt repo to sources
  # unless the app name is code-oss
  # as we are renaming the application
  # we need to edit a line in the post install template
  sed -i "s/code-oss/${BINARY_NAME}/" resources/linux/debian/postinst.template

  # fix the packages metadata
  # code.appdata.xml
  sed -i "s|Visual Studio Code|${APP_NAME}|g" resources/linux/code.appdata.xml
  sed -i "s|https://code.visualstudio.com/docs/setup/linux|${HOMEPAGE_URL}|" resources/linux/code.appdata.xml
  sed -i "s|https://code.visualstudio.com|${HOMEPAGE_URL}|" resources/linux/code.appdata.xml

  # control.template
  sed -i "s|Microsoft Corporation <vscode-linux@microsoft.com>|${COMPANY_NAME} ${HOMEPAGE_URL}|"  resources/linux/debian/control.template
  sed -i "s|Visual Studio Code|${APP_NAME}|g" resources/linux/debian/control.template
  sed -i "s|https://code.visualstudio.com/docs/setup/linux|${HOMEPAGE_URL}|" resources/linux/debian/control.template
  sed -i "s|https://code.visualstudio.com|${HOMEPAGE_URL}|" resources/linux/debian/control.template

  # code.spec.template
  sed -i "s|Microsoft Corporation|${COMPANY_NAME}|" resources/linux/rpm/code.spec.template
  sed -i "s|Visual Studio Code Team <vscode-linux@microsoft.com>|${COMPANY_NAME} ${HOMEPAGE_URL}|" resources/linux/rpm/code.spec.template
  sed -i "s|Visual Studio Code|${APP_NAME}|g" resources/linux/rpm/code.spec.template
  sed -i "s|https://code.visualstudio.com/docs/setup/linux|${HOMEPAGE_URL}|" resources/linux/rpm/code.spec.template
  sed -i "s|https://code.visualstudio.com|${HOMEPAGE_URL}|" resources/linux/rpm/code.spec.template

  # templates.template
  sed -i "s|Visual Studio Code|${APP_NAME}|g" resources/linux/debian/templates.template
  sed -i "s|VS Code|${APP_NAME}|g" resources/linux/debian/templates.template resources/linux/rpm/code.spec.template
  sed -i "s|Code editing. Redefined.|${APP_NAME} development environment|" resources/linux/debian/control.template resources/linux/rpm/code.spec.template
elif [[ "${OS_NAME}" == "windows" ]]; then
  # code.iss
  sed -i "s|https://code.visualstudio.com|${HOMEPAGE_URL}|" build/win32/code.iss
  sed -i "s|Microsoft Corporation|${COMPANY_NAME}|" build/win32/code.iss
  sed -i "s|Visual Studio Code|${APP_NAME}|g" build/win32/code.iss
  sed -i "s|VS Code|${APP_NAME}|g" build/win32/code.iss
fi

cd ..
