# source: https://github.com/DLR-FT/sysml-v2-nix/tree/main
{
  lib,
  mkSbtDerivation,
  sbt,
  fetchFromGitHub,
  makeWrapper,
  unzip,
  gawk,
  jdk11_headless,
}:

let
  pname = "SysML-v2-API-Services";
  mainProgram = lib.strings.toLower pname;

  # long live the legacy...
  # 2023-11-13: jdk17 breaks, the upstream projects requires Java 11
  java = jdk11_headless;

  sbtWithCustomJava = sbt.override { jre = java; };

  # necessary because of
  # https://github.com/zaninime/sbt-derivation/issues/17
  mkSbtDerivationWithCustomJava = mkSbtDerivation.withOverrides {
    sbt = sbtWithCustomJava;
  };

in
mkSbtDerivationWithCustomJava rec {
  pname = "SysML-v2-API-Services";
  version = "2025-02";
  src = fetchFromGitHub {
    owner = "Systems-Modeling";
    repo = pname;
    rev = version;
    sha256 = "sha256-8qD9HfGHmEc/2D367bEEnRdQXvKKZlZfmDF/vs4FOXo=";
  };
  depsSha256 = "sha256-478/yy/oETYHAvCxPL3H0I5rSkNV+eza72/cEq5nSxw=";

  nativeBuildInputs = [
    makeWrapper
    unzip
  ];

  buildPhase = ''
    runHook preBuild
    sbt dist
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    unzip target/universal/*.zip
    mv sysml-* $out
    runHook postInstall
  '';
  preFixup = ''
    wrapProgram $out/bin/sysml-v2-api-services \
      --suffix PATH : ${
        lib.makeBinPath ([
          gawk
          java
        ])
      }
  '';
  meta = { inherit mainProgram; };
}
