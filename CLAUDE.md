# Rattle starter

Rattle is Anthropic's Rust-like language with machine-checked contracts. It isn't Rust, and its proofs are in AnTT, which isn't Lean or Agda. Read the `rattle` skill before you write `.rt` files, and the `antt` skill before you write `.antt` files. Both come from the pinned submodule.

- Where the skills and upstream's docs say `bazel`, use `tools/bazel`.
- The compiler is `third_party/rattle/rattle/build/rattle`. Nothing builds without it, and `tools/setup.sh` takes hours to make it, so ask before you start that.
- `third_party/rattle` is upstream's source. Don't edit it.
- `tools/bazel run //numbers:numbers.dev` is a quick recheck. Only `tools/bazel build` proves a crate.
- Give each crate a folder of its own, since a rule takes all of its package's `src/`, `specs/` and `proofs/`.
