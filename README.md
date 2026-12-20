# Rattle starter

A small project in [Rattle](https://github.com/anthropics/rattle), Anthropic's Rust-like language with machine-checked contracts. `numbers` is a library with one function that is proved to meet its contract, and `app` is a program that calls it.

Rattle is a research preview. Upstream says that it isn't maintained or security audited and that it has known holes, so don't use it in production.

## Setting up

You need x86-64 Linux with AVX2, gcc, curl, git, 32 GiB of memory and about 10 GB of disk. Then run this once:

```sh
tools/setup.sh
```

There is no prebuilt compiler, so this builds it from source. Upstream's figure is four to six hours on 12 cores. To keep it going after you log out, run `nohup tools/setup.sh > setup.log 2>&1 &` instead.

Everything goes in this folder, except for Bazel's caches in `~/.cache`. One of those, `~/.cache/research-rattle`, is shared with other Rattle projects on the same machine and holds several GB. `.bazelrc` sets it.

## Working on it

| Command | What it does |
|---|---|
| `tools/bazel run //app` | Proves the app and the crates that it uses, then runs it |
| `tools/bazel test //...` | Proves everything, and runs the tests |
| `tools/bazel run //numbers:numbers.dev` | Rechecks a crate quickly while you edit, and prints the goals that are still open. Only a normal build proves the crate. |

The first build also checks Rattle's own logic and standard library, which upstream says takes about 5 minutes on 12 cores. An error about a missing `build/rattle` means that the compiler isn't built yet.

## Layout

| Path | Contents |
|---|---|
| `numbers/src/` | The code and its contracts |
| `numbers/specs/` | The definitions that the contracts use |
| `numbers/proofs/` | The proofs, which the build checks |
| `app/` | The program. Each crate needs a folder of its own. |
| `third_party/rattle/` | The compiler's source, pinned as a submodule |

To learn the language, read [the guide](third_party/rattle/rattle/docs/GUIDE.md).

`max` and its proof come from an example in Rattle's guide, which is Copyright 2026 Anthropic PBC and under the [Apache License 2.0](third_party/rattle/LICENSE).
