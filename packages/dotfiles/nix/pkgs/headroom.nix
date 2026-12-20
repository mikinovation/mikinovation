{
  lib,
  python3Packages,
  fetchurl,
  autoPatchelfHook,
  stdenv,
}:

let
  wheels = {
    x86_64-linux = {
      url = "https://files.pythonhosted.org/packages/d4/c6/099a91c0c8f16c3d9236abf0dd8621176d1994929c25e6fabb3396a5a22c/headroom_ai-0.46.0-cp310-abi3-manylinux_2_28_x86_64.whl";
      hash = "sha256-EwIUYjTE+LpMUzs9cLz8IA7L8AHXGXVjVF137UQ8V0w=";
    };
    aarch64-darwin = {
      url = "https://files.pythonhosted.org/packages/23/15/6a0cc733a568db92ec0a70ffcd191886b70f31150ca149cded875e4fac7d/headroom_ai-0.46.0-cp310-abi3-macosx_11_0_arm64.whl";
      hash = "sha256-b/thYFxpnCUf2/KnOCxoVohp4TVl+juIlhcXd1+m5+E=";
    };
  };
  wheel =
    wheels.${stdenv.hostPlatform.system}
      or (throw "headroom: unsupported platform ${stdenv.hostPlatform.system}");
in
python3Packages.buildPythonApplication rec {
  pname = "headroom-ai";
  version = "0.46.0";
  format = "wheel";

  src = fetchurl { inherit (wheel) url hash; };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];

  dependencies = with python3Packages; [
    tiktoken
    pydantic
    litellm
    click
    rich
    opentelemetry-api
    ast-grep-cli
    pyyaml
    tomlkit
    filelock
    truststore
    hf-xet

    fastapi
    uvicorn
    orjson
    httpx
    h2
    openai
    mcp
    magika
    zstandard
    websockets
    python-socks
    onnxruntime
    transformers
    watchdog
    sqlite-vec
  ];

  dontCheckRuntimeDeps = true;

  pythonImportsCheck = [ "headroom" ];

  meta = {
    description = "Context compression layer for AI agents";
    homepage = "https://github.com/headroomlabs-ai/headroom";
    license = lib.licenses.asl20;
    mainProgram = "headroom";
    platforms = builtins.attrNames wheels;
  };
}
