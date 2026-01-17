# Liburing.jl

Thin Julia bindings for liburing with a small idiomatic layer focused on file IO.

## Sync example

```julia
using Liburing

ring = Ring(8)
io = open(ring, "example.txt"; flags=0, mode=0) # defaults to AT_FDCWD
buf = Vector{UInt8}(undef, 1024)
n = read!(io, buf)
close(io)
close(ring)
```

## Async example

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

## Notes
- Keep buffers (and NUL-terminated paths from `cstr`) alive until operations complete.
- Use `register_buffers!` and `register_files!` for fixed resources.
