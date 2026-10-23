# Cloudflare's `cf` CLI (https://developers.cloudflare.com/cf/).
# Only shipped as an npm package, so we pin it via package-lock.json;
# `npmDeps` is a fixed-output derivation fetched from that lockfile.
# To bump: edit the version in package.json, run
#   npm install --package-lock-only --ignore-scripts
# and update npmDepsHash.
{
  lib,
  buildNpmPackage,
  nodejs_22,
}:
buildNpmPackage {
  pname = "cf";
  version = "1.0.0-beta.21";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./package.json
      ./package-lock.json
    ];
  };

  # nixpkgs' nodejs_24 is older than cf's engines floor (^24.22).
  nodejs = nodejs_22;

  npmDepsHash = "sha256-rFxsKOqXj2VWoKDtBEAN8cYVqh0BA5sMkZxRxHF6zYA=";

  dontNpmBuild = true;
  npmFlags = ["--ignore-scripts"];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib $out/bin
    cp -r node_modules $out/lib/node_modules
    ln -s $out/lib/node_modules/cf/bin/cf $out/bin/cf
    runHook postInstall
  '';

  meta = {
    description = "Cloudflare's unified CLI";
    homepage = "https://developers.cloudflare.com/cf/";
    license = with lib.licenses; [mit asl20];
    mainProgram = "cf";
  };
}
