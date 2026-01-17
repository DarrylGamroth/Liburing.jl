# Liburing.jl

Thin Julia bindings for liburing with a small idiomatic layer focused on file IO.

## Sync example

```julia
using Liburing

ring = Ring(8)
fd = openat!(ring, -100, "example.txt"; flags=0, mode=0) # -100 == AT_FDCWD
buf = Vector{UInt8}(undef, 1024)
n = read!(ring, fd, buf; offset=0)
close_fd!(ring, fd)
close(ring)
```

## Async example

```julia
using Liburing

ring = Ring(8)
fd = openat!(ring, -100, "example.txt"; flags=0, mode=0)
buf = Vector{UInt8}(undef, 1024)

ch, task = start_cqe_loop(ring)

sqe_entry = sqe(ring)
prep_read!(sqe_entry, fd, buf; offset=0)
set_data!(sqe_entry, 1)
submit!(ring)

res = take!(ch)
@show res.user_data res.res res.flags

close_fd!(ring, fd)
close(ring)
```

## Notes
- Keep buffers (and NUL-terminated paths from `cstr`) alive until operations complete.
- Use `register_buffers!` and `register_files!` for fixed resources.
