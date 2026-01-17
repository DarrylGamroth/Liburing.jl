# Liburing.jl Phased Plan

## Phase 1: Core API Stabilization
- [x] Document core types and lifecycle (`Ring`, `SQE`, `CQE`, `close!`, `isopen`).
- [x] Standardize error handling and result helpers.
- [x] Add CQE iteration helpers (batch peek, simple drain loop).
- [x] Add unit tests for ring lifecycle and basic submit/wait errors.
- [x] Add kernel feature gating helpers (detect missing ops, friendly errors).

## Phase 2: Common Operations
- [ ] Add prep helpers focused on file ops: `openat`, `close`, `readv`, `writev`, `fsync`, `statx`, `fallocate`.
- [ ] Add poll helpers (`prep_poll_add!`, `prep_poll_remove!`) and expose common poll flags.
- [ ] Add sync wrappers for file ops where it makes sense.
- [ ] Add a minimal async completion loop (CQE processing task + channel or callback).
- [ ] Expose helpers for common SQE flags (link, drain, async, fixed file).
- [ ] Add unit tests for each prep helper with minimal smoke checks.
- [ ] Add cancellation and timeout helpers for async flows.

## Phase 3: Registration and Buffering
- [ ] Add registration APIs for fixed buffers and files.
- [ ] Add support for buffer rings and buffer selection.
- [ ] Provide safe `user_data` mapping utilities for Julia objects.
- [ ] Add unit tests for registration APIs and buffer ring setup.
- [ ] Add buffer lifetime guidance and pinning helpers for async use.

## Phase 4: Higher-Level Workflows
- [ ] Add batched submit/wait helpers and CQE processing patterns.
- [ ] Add multishot helpers where appropriate (e.g. accept/recv).
- [ ] Provide examples and tests for typical workflows.
- [ ] Add unit tests for batched workflows and multishot patterns.
- [ ] Add README examples for file async/sync workflows.
- [ ] Add Linux-only CI/test scaffolding with temp-file fixtures.
