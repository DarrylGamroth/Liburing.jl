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
