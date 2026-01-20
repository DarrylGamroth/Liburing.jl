using Liburing

if !Sys.islinux()
    error("io_uring is only supported on Linux.")
end

const O_RDWR = 0x0002

path, tmp = mktemp()
write(tmp, "hello")
close(tmp)

ring = Ring(8)
io = open(ring, path; flags=O_RDWR, mode=0)

# Read with a linked timeout.
buf = Vector{UInt8}(undef, 5)
sqe_entry = sqe(ring)
sqe_entry === nothing && error("no SQE available")
prep_read!(sqe_entry, fd(io), buf; offset=0)
set_data!(sqe_entry, 1)
GC.@preserve buf begin
    submit_with_timeout!(ring, sqe_entry; timeout=0.5, timeout_user_data=2)
    for res in wait_cqes!(ring, 2)
        @show res.user_data res.res
    end
end
@show String(buf)

# Write with a linked timeout.
data = Vector{UInt8}(codeunits(" world"))
sqe_w = sqe(ring)
sqe_w === nothing && error("no SQE available")
prep_write!(sqe_w, fd(io), data; offset=5)
set_data!(sqe_w, 3)
GC.@preserve data begin
    submit_with_timeout!(ring, sqe_w; timeout=0.5, timeout_user_data=4)
    for res in wait_cqes!(ring, 2)
        @show res.user_data res.res
    end
end

close(io)
close(ring)

@show read(path, String)
