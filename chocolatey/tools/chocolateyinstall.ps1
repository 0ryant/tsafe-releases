$ErrorActionPreference = 'Stop'

# tsafe 4.3.3, default-core-full stack (tsafe, tsafe-ui, tsafe-agent, tsafe-mcp),
# downloaded from the GitHub Release for tag tsafe-v4.3.3 and verified by SHA-256.
# The executables ship unsigned. See the release page for scope.

$packageName = 'tsafe'
$toolsDir    = "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)"
$url64       = 'https://github.com/0ryant/tsafe-releases/releases/download/tsafe-v4.3.3/tsafe-4.3.3-default-core-full-x86_64-pc-windows-msvc.zip'
$checksum64  = 'a167d925ef22fa59612aeccecf7936789186609bd8c84aadcfce51c38b75fdc8'

$packageArgs = @{
  packageName    = $packageName
  unzipLocation  = $toolsDir
  url64bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# The archive unpacks into one versioned folder. Chocolatey shims every .exe under
# tools\ automatically, so tsafe, tsafe-ui, tsafe-agent and tsafe-mcp land on PATH.
# Manpages ship under share\man for reference; nothing else is written outside tools\.
