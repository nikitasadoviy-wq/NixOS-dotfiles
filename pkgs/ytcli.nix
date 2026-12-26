{
  lib,
  python3Packages,
  fetchPypi,
  makeWrapper,
  mpv,
  mpv-unwrapped,
  yt-dlp,
  ffmpeg,
}:

python3Packages.buildPythonApplication {
  pname = "ytcli-tui";
  version = "1.0.0";
  format = "pyproject";

  src = fetchPypi {
    # PyPI normalizes this distribution's archive name with underscores.
    pname = "ytcli_tui";
    version = "1.0.0";
    hash = "sha256-j73O/8diqcPmoCIYYfFHF1Un9UHsp0ixawaYfwGHuSE=";
  };

  nativeBuildInputs = [
    makeWrapper
    python3Packages.setuptools
    python3Packages.wheel
  ];

  # The PyPI sdist has a stale typo ("python-mpu") in its dependency
  # metadata. Nixpkgs provides this binding as python3Packages.mpv and
  # its installed distribution name is "mpv".
  postPatch = ''
    grep -RIl 'python-mpu\|python-mpv' . | while IFS= read -r file; do
      sed -i -e 's/python-mpu/mpv/g' -e 's/python-mpv/mpv/g' "$file"
    done
  '';

  dependencies = with python3Packages; [
    textual
    yt-dlp
    mpv
    pillow
  ];

  postFixup = ''
    wrapProgram "$out/bin/ytcli" \
      --prefix PATH : ${lib.makeBinPath [ mpv yt-dlp ffmpeg ]} \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ mpv-unwrapped ]}
  '';

  meta = {
    description = "Keyboard-driven YouTube and YouTube Music TUI player";
    homepage = "https://github.com/CloudSnapManage/ytcli";
    license = lib.licenses.mit;
    mainProgram = "ytcli";
    platforms = lib.platforms.linux;
  };
}
