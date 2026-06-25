# asdf-hypercollider

An [asdf](https://asdf-vm.com) / [mise](https://mise.jdx.dev) plugin for
installing prebuilt [HyperCollider](https://github.com/rjungemann/hypercollider)
releases.

```toml
# .mise.toml
[tools]
hypercollider = "latest"
# node = "20"   # only needed if you'll use the -wasm shims directly
```

```bash
mise plugin install hypercollider https://github.com/rjungemann/asdf-hypercollider.git
mise install hypercollider@latest
mise exec -- hclang --help
```

## What you get

The canonical `hclang` / `hcsynth` commands point at the **WAMR-native**
binaries — fully self-contained, no Node dependency. The Node WASM
shims are kept as `-wasm` aliases for users who specifically want them.

| Command              | Resolves to       | Hosted by         | Needs Node |
|----------------------|-------------------|--------------------|------------|
| `hclang`             | `hclang-wamr-full`  | native WAMR host   | no         |
| `hcsynth`            | `hcsynth-wamr-full` | native WAMR host   | no         |
| `hclang-wamr-full`   | —                 | native WAMR host   | no         |
| `hcsynth-wamr-full`  | —                 | native WAMR host   | no         |
| `hclang-wasm`        | —                 | Node + WASM        | yes        |
| `hcsynth-wasm`       | —                 | Node + WASM        | yes        |

On the wasm-only tarball (for targets without a native build) the
canonical `hclang` / `hcsynth` fall back to the `-wasm` shims.

## How it works

The plugin downloads
`hypercollider-v<X.Y.Z>-<arch>-<os>.tar.gz` from the GitHub release for
the requested version, verifies the published `.sha256` sidecar, and
extracts it into the mise install path. No source build, no Emscripten,
no CMake.

If you ask for a version on a target with no prebuilt asset, the plugin
errors out by default. Source builds are gated by the
`HYPERCOLLIDER_BUILD_FROM_SOURCE=1` env var so `mise install` never
silently kicks off a 10-minute emcc compile.

The plugin and the [Homebrew formula](https://github.com/rjungemann/hypercollider/blob/main/Formula/hypercollider.rb)
are independent installers consuming the same release artifacts.

## Targets

Prebuilt assets are published for:

- `x86_64-linux`
- `arm64-macos`

Other targets fall back to the opt-in source build.

## Environment

`bin/exec-env` exports these on every shim invocation:

| Variable           | Default                                 |
|--------------------|------------------------------------------|
| `HC_LIBEXEC_DIR`   | `$ASDF_INSTALL_PATH/libexec`             |
| `HC_CLASSLIB_DIR`  | `$ASDF_INSTALL_PATH/share/hypercollider/classlib` |

Set either explicitly to point HyperCollider at a different libexec or
class library without re-extracting.

## Maintenance

This plugin lives in its own repo so iteration is decoupled from the
HyperCollider engine release cadence. The only contract it depends on is
the GitHub release asset naming convention — change those and the
plugin's `lib/utils.bash` is the one place to update.
