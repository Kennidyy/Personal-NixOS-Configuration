{ openbot, pkgs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  upstream = openbot.packages.${system}.openbot;
  upstreamPkgs = openbot.inputs.nixpkgs.legacyPackages.${system};

  # OpenBot 0.84.0 creates ephemeral tool-less text turns without a native
  # environment. The Web bridge needs a canonical rollout to verify the
  # read-only permission policy. Keep the sandbox and disabled tools intact.
  # Remove this version-specific workaround when upstream fixes the caller.
  patchCoordinator = pkgs.writeText "openbot-web-coordinator.py" ''
    import hashlib
    import json
    import shutil
    import struct
    import sys
    from pathlib import Path

    archive = Path(sys.argv[1])
    replacement = archive.with_suffix(".patched.asar")

    def digest(data):
        return hashlib.sha256(data).hexdigest()

    def replace_once(source, old, new):
        if source.count(old) != 1:
            raise ValueError(f"Unexpected OpenBot bundle: {old!r}")
        return source.replace(old, new, 1)

    def entries(directory):
        for entry in directory.values():
            if "files" in entry:
                yield from entries(entry["files"])
            elif "offset" in entry:
                yield entry

    with archive.open("rb") as original:
        magic, header_size, payload_size, json_size = struct.unpack("<4I", original.read(16))
        if magic != 4 or payload_size != header_size - 4 or json_size > payload_size - 4:
            raise ValueError("Unexpected ASAR header")
        header = json.loads(original.read(json_size))
        data_start = 8 + header_size
        target = header["files"]["out"]["files"]["main"]["files"]["index.js"]
        offset = int(target["offset"])
        size = target["size"]
        original.seek(data_start + offset)
        bundle = original.read(size)
        integrity = target["integrity"]
        if integrity["algorithm"] != "SHA256" or digest(bundle) != integrity["hash"]:
            raise ValueError("OpenBot bundle integrity mismatch")

        start = bundle.index(b"var toollessTurn =")
        end = bundle.index(b"function providerFailure(", start)
        function = bundle[start:end]
        function = replace_once(
            function,
            b"const config = yield* toollessConfig(client, mode);",
            b"const config = yield* toollessConfig(client, mode);\n"
            b"\t\tconst webTextTurn = client.provider === \"codex\" && mode === \"text\" && model.id.startsWith(\"chatgpt-web/\");",
        )
        function = replace_once(function, b"ephemeral: true,", b"ephemeral: !webTextTurn,")
        function = replace_once(function, b"persistSession: false,", b"persistSession: webTextTurn,")
        function = replace_once(function, b"environments: [],", b"...webTextTurn ? {} : { environments: [] },")
        function = replace_once(
            function,
            b"client.request(\"turn/start\", {\n\t\t\tthreadId,",
            b"client.request(\"turn/start\", {\n\t\t\tthreadId,\n\t\t\t...webTextTurn ? { cwd } : {},",
        )
        patched = bundle[:start] + function + bundle[end:]
        delta = len(patched) - size
        target["size"] = len(patched)
        integrity["hash"] = digest(patched)
        block_size = integrity["blockSize"]
        integrity["blocks"] = [digest(patched[i:i + block_size]) for i in range(0, len(patched), block_size)]
        for entry in entries(header["files"]):
            if int(entry["offset"]) > offset:
                entry["offset"] = str(int(entry["offset"]) + delta)

        encoded = json.dumps(header, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
        padding = (-len(encoded)) % 4
        payload_size = 4 + len(encoded) + padding
        with replacement.open("wb") as output:
            output.write(struct.pack("<4I", 4, payload_size + 4, payload_size, len(encoded)))
            output.write(encoded)
            output.write(bytes(padding))
            original.seek(data_start)
            remaining = offset
            while remaining:
                chunk = original.read(min(remaining, 1024 * 1024))
                if not chunk:
                    raise ValueError("Truncated ASAR archive")
                output.write(chunk)
                remaining -= len(chunk)
            output.write(patched)
            original.seek(data_start + offset + size)
            shutil.copyfileobj(original, output)
    replacement.replace(archive)
  '';

  package = if pkgs.stdenv.hostPlatform.isLinux && upstream.version == "0.84.0" then
    upstream.override {
      appimageTools = upstreamPkgs.appimageTools // {
        extract = args: upstreamPkgs.appimageTools.extract (args // {
          postExtract = (args.postExtract or "") + ''
            ${pkgs.python3}/bin/python3 ${patchCoordinator} "$out/resources/app.asar"
          '';
        });
      };
    }
  else upstream;
in
{
  environment.systemPackages = [ package ];
}
