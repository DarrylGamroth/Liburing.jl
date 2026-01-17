# Idiomatic Julia Implementation Plan

## Stage 1: Dispatch-Oriented API
- [x] Use multiple dispatch for vectored I/O by overloading `read!`/`write!` on buffer types.
- [x] Keep `readv!`/`writev!` as internal aliases or remove from exports.
- [x] Update tests and docs to avoid Base name ambiguity (explicit `Liburing.read!` when needed).

## Stage 2: UringFile Wrapper
- [x] Add `UringFile` wrapper type for a ring + fd.
- [x] Implement `Base.read!`, `Base.write`, `Base.close`, `Base.isopen`, `Base.fd` for `UringFile`.
- [x] Provide `open(ring::Ring, path; flags, mode)` and `open(ring::Ring, path; ...) do io ... end`.

## Stage 3: Completion Stream
- [x] Add a `CompletionStream` iterator for CQE snapshots.
- [x] Provide `completions(ring)` that yields `CqeResult` values.
- [x] Add tests for iteration behavior.

## Stage 4: Registry Collection Semantics
- [x] Add `getindex`/`setindex!`/`pop!` for `UserDataRegistry`.
- [x] Update docs/tests to use collection-style access.
