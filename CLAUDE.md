# Rattle starter

Rattle is Anthropic's Rust-like language with machine-checked contracts. It isn't Rust, and its proofs are in AnTT, which isn't Lean or Agda. Read the `rattle` skill before you write `.rt` files, and the `antt` skill before you write `.antt` files. Both come from the pinned submodule.

- Where the skills and upstream's docs say `bazel`, use `tools/bazel`.
- The compiler is `third_party/rattle/rattle/build/rattle`. Nothing builds without it, and `tools/setup.sh` takes hours to make it, so ask before you start that.
- `third_party/rattle` is upstream's source. Don't edit it.
- `tools/bazel run //numbers:numbers.dev` is a quick recheck. Only `tools/bazel build` proves a crate.
- Give each crate a folder of its own, since a rule takes all of its package's `src/`, `specs/` and `proofs/`.

## Proof tips

- If `auto` leaves goals about slices, indexing or `get_or`, try `with_elements` as the default tactic. It comes from the same module and includes `auto`.
- For anything beyond a small function, write a pure function in `specs/` that mirrors the code, prove lemmas about it, and have the contract say that the code's result equals it.
- AnTT can check those pure lemmas alone in about a second, with `third_party/rattle/rattle/build/cargo/release/antt check`. The `antt` skill shows the project file that this needs. Keep that project and its cache outside the submodule.
- The default tactic may not use a type's invariant in a later `ensures`. Cite your answer for the invariant's own goal, as in `impl-Ledger-post-invariant_of-self known.at-invariant_of-self`, where `post` is a method of `Ledger`.
- `data`, `open` and `as` are reserved words in AnTT, and `yes` and `no` are constructors, so don't use any of them as variables.
- A `where` helper can't call the lemma that it belongs to. Pass the recursive call in as an argument.
- After a proof passes, break the code on purpose and check that the build refuses it, since a weak contract can pass too.
