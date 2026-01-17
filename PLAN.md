# Liburing.jl Phased Plan

## Phase 1: Core API Stabilization
- [x] Document core types and lifecycle (`Ring`, `SQE`, `CQE`, `close!`, `isopen`).
- [x] Standardize error handling and result helpers.
- [x] Add CQE iteration helpers (batch peek, simple drain loop).
- [x] Add unit tests for ring lifecycle and basic submit/wait errors.
- [x] Add kernel feature gating helpers (detect missing ops, friendly errors).

## Phase 2: Common Operations
- [x] Add prep helpers focused on file ops: `openat`, `close`, `readv`, `writev`, `fsync`, `statx`, `fallocate`.
- [x] Add poll helpers (`prep_poll_add!`, `prep_poll_remove!`) and expose common poll flags.
- [x] Add sync wrappers for file ops where it makes sense.
- [x] Add a minimal async completion loop (CQE processing task + channel or callback).
- [x] Expose helpers for common SQE flags (link, drain, async, fixed file).
- [x] Add unit tests for each prep helper with minimal smoke checks.
- [x] Add cancellation and timeout helpers for async flows.

## Phase 3: Registration and Buffering
- [x] Add registration APIs for fixed buffers and files.
- [x] Add support for buffer rings and buffer selection.
- [x] Provide safe `user_data` mapping utilities for Julia objects.
- [x] Add unit tests for registration APIs and buffer ring setup.
- [x] Add buffer lifetime guidance and pinning helpers for async use.

## Phase 4: Higher-Level Workflows
- [x] Add batched submit/wait helpers and CQE processing patterns.
- [x] Add multishot helpers where appropriate (e.g. accept/recv).
- [x] Provide examples and tests for typical workflows.
- [x] Add unit tests for batched workflows and multishot patterns.
- [x] Add README examples for file async/sync workflows.
- [x] Add Linux-only CI/test scaffolding with temp-file fixtures.
