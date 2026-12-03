{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "outfit";
  version = "1.1-unstable-2023-03-26";

  src = fetchFromGitHub {
    owner = "Outfitio";
    repo = "Outfit-Fonts";
    rev = "902773808eb372f70fb34e8946dd1ffe604efc79";
    hash = "sha256-k7tAuUdZ6jjPesy1bTJ0mWIm7qXZp0r+cMvja0w2T60=";
  };

  installPhase = ''
    runHook preInstall
    install -Dm444 fonts/ttf/*.ttf -t $out/share/fonts/truetype/outfit
    runHook postInstall
  '';

  meta = {
    description = "A geometric sans-serif typeface by Outfit.io";
    homepage = "https://github.com/Outfitio/Outfit-Fonts";
    license = lib.licenses.ofl;
  };
}
