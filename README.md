# Liburing.jl

Thin Julia bindings for liburing with a small, idiomatic layer focused on file I/O.
The low-level C API is available via the `LiburingC` module.

## Requirements
- Linux with a kernel that supports the opcodes you plan to use.
- `Liburing_jll` provides the shared library.

## Quick start (sync)

```julia
using Liburing

ring = Ring(8)
io = open(ring, "example.txt"; flags=0, mode=0) # defaults to AT_FDCWD
buf = Vector{UInt8}(undef, 1024)
n = read!(io, buf)
close(io)
close(ring)
```

## Ring params (high level)

```julia
params = ring_params(
    sqpoll=true,
    sqpoll_idle_ms=200,
    sq_thread_cpu=2,
    iopoll=false,
    cq_entries=2048,
)

ring = Ring(1024; params=params)
```

You can also pass the same knobs directly to `Ring`:

```julia
ring = Ring(1024; sqpoll=true, sqpoll_idle_ms=200, sq_thread_cpu=2, cq_entries=2048)
```

Flags can be combined explicitly:

```julia
flags = IORING_SETUP_SQPOLL | IORING_SETUP_CQSIZE | IORING_SETUP_SINGLE_ISSUER
params = ring_params(; flags=flags, sqpoll_idle_ms=200, cq_entries=2048)
ring = Ring(1024; params=params)
```

## Async with a CQE channel

`start_cqe_loop` returns a `Channel{CqeResult}` and a `Task`.
Consume the channel with `take!` or a `for` loop.

```julia
using Liburing

ring = Ring(8)
io = open(ring, "example.txt"; flags=0, mode=0)
buf = Vector{UInt8}(undef, 1024)

ch, task = start_cqe_loop(ring)

sqe_entry = sqe(ring)
prep_read!(sqe_entry, fd(io), buf; offset=0)
set_data!(sqe_entry, 1)
submit!(ring)

res = take!(ch)
@show res.user_data res.res res.flags

close(io)
close(ring)
```

## Async with a completion iterator

```julia
using Liburing

ring = Ring(8)
sqe_entry = sqe(ring)
prep_nop!(sqe_entry)
set_data!(sqe_entry, 42)
submit!(ring)

for res in completions(ring)
    @show res.user_data res.res res.flags
    break
end

close(ring)
```

## Working with buffers

- APIs expect `AbstractVector{UInt8}`. Non-contiguous buffers are rejected; call
  `as_contiguous(buf)` to copy into a safe `Vector{UInt8}`.
- Keep buffers (and NUL-terminated paths from `cstr`) alive until operations complete.
- Use `GC.@preserve` around buffers when submitting async operations.

## Vectored I/O

```julia
bufs = [Vector{UInt8}(undef, 128), Vector{UInt8}(undef, 256)]
read!(ring, fd(io), bufs; offset=0)
write!(ring, fd(io), bufs; offset=0)
```

## Registration (fixed resources)

```julia
buf = Vector{UInt8}(undef, 4096)
reg = register_buffers!(ring, [buf])
regf = register_files!(ring, [fd(io)])
unregister_buffers!(reg)
unregister_files!(regf)
```

Fixed buffer I/O can then use `prep_*_fixed!`:

```julia
sqe_entry = sqe(ring)
prep_write_fixed!(sqe_entry, fd(io), reg; buf_index=0)
```

## Poll, timeouts, cancellation

```julia
sqe_entry = sqe(ring)
prep_poll_add!(sqe_entry, fd(io), POLLIN | POLLOUT)
prep_timeout!(sqe_entry, Ref(kernel_timespec(0, 1)); count=0, flags=0)
prep_cancel!(sqe_entry, 123; flags=0)
```

## User data registry

```julia
registry = UserDataRegistry()
id = set_data!(sqe_entry, registry, "token")
token = take_userdata!(registry, id)
```

## Buffer rings (advanced)

```julia
br = setup_buf_ring(ring, 8, 1)
buf_ring_add!(br, Vector{UInt8}(undef, 256), 0)
buf_ring_advance!(br, 1)
Liburing.close!(br)
```

## Notes
- Use `opcode_supported` / `ensure_opcode_supported` to gate kernel features.
- Prefer `UringFile` (`open(ring, ...)`) for Base-style `read!`/`write`.
- See `examples/link_timeout.jl` and `examples/file_timeout.jl` for runnable timeout demos.

## API reference (high level)

Types
- `Ring(entries)` io_uring instance; `close(ring)` releases resources.
- `SQE`/`CQE` submission/completion wrappers.
- `CqeResult` snapshot of `user_data`, `res`, `flags`.
- `UringFile` `IO` wrapper for `ring` + file descriptor.
- `RingParams` high-level `io_uring_params` wrapper from `ring_params`.
- `CompletionStream` iterator from `completions(ring)`.
- `RegisteredBuffers` / `RegisteredFiles` for fixed resources.
- `BufRing` for buffer selection.
- `UserDataRegistry` maps `user_data` to Julia objects.
- Open flags: `O_RDONLY`, `O_WRONLY`, `O_RDWR`, `O_CREAT`, `O_EXCL`, `O_TRUNC`,
  `O_APPEND`, `O_NONBLOCK`, `O_DSYNC`, `O_SYNC`, `O_DIRECT`, `O_DIRECTORY`,
  `O_NOFOLLOW`, `O_LARGEFILE`, `O_TMPFILE`, `O_CLOEXEC`.
- Setup flags: `IORING_SETUP_SQPOLL`, `IORING_SETUP_IOPOLL`, `IORING_SETUP_SQ_AFF`,
  `IORING_SETUP_CQSIZE`, `IORING_SETUP_SQE128`, `IORING_SETUP_CQE32`, ...

Core flow
- `sqe(ring)` get an SQE (or `nothing`).
- `prep_*!(sqe, ...)` populate SQE fields.
- `set_data!(sqe, id)` attach user data.
- `submit!(ring)` or `submit_and_wait!(ring, n)`.
- `wait_cqe!(ring; timeout=...)` / `try_wait_cqe!(ring; timeout=...)` retrieve CQEs.
- `seen!(ring, cqe)` mark completion consumed.

Convenience
- `start_cqe_loop(ring)` returns a `Channel{CqeResult}` + `Task`.
- `completions(ring)` iterator over `CqeResult`.
- `read!(ring, fd, buf)` / `write!(ring, fd, buf)` sync wrappers.
- `open(ring, path)` returns `UringFile` for Base `read!`/`write`.
- `submit_with_timeout!(ring, sqe; timeout=...)` links a timeout to an SQE.
- `register_buffers!`, `register_files!` for fixed resources.
- `setup_buf_ring`, `select_buffer!` for buffer selection.

## Recipes

### Batch two operations
```julia
sqe1 = sqe(ring)
sqe2 = sqe(ring)
prep_nop!(sqe1)
prep_nop!(sqe2)
set_data!(sqe1, 1)
set_data!(sqe2, 2)
results = submit_and_wait_cqes!(ring, 2)
```

### Timeout an operation
```julia
sqe_entry = sqe(ring)
prep_nop!(sqe_entry)
submit_with_timeout!(ring, sqe_entry; timeout=0.1)
cqe = wait_cqe!(ring)
seen!(ring, cqe)
```

### Cancel by user_data
```julia
sqe_entry = sqe(ring)
prep_cancel!(sqe_entry, 123; flags=0)
submit!(ring)
```

### Poll for readiness
```julia
sqe_entry = sqe(ring)
prep_poll_add!(sqe_entry, fd(io), POLLIN | POLLOUT)
submit!(ring)
```

### Fixed buffers
```julia
buf = Vector{UInt8}(undef, 4096)
reg = register_buffers!(ring, [buf])
prep_read!(sqe(ring), fd(io), buf; offset=0)
submit!(ring)
unregister_buffers!(reg)
```

### Use the CQE channel
```julia
ch, task = start_cqe_loop(ring)
for res in ch
    @show res.user_data res.res res.flags
    break
end
```

### Wait with a timeout
```julia
cqe = try_wait_cqe!(ring; timeout=0.05)
cqe === nothing || seen!(ring, cqe)
```
