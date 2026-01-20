using Liburing

if !Sys.islinux()
    error("io_uring is only supported on Linux.")
end

# Example 1: NOP + linked timeout (timeout CQE is typically -ECANCELED).
ring = Ring(8)
sqe = sqe(ring)
sqe === nothing && error("no SQE available")
prep_nop!(sqe)
set_data!(sqe, 1)
submit_with_timeout!(ring, sqe; timeout=0.5, timeout_user_data=2)
for res in wait_cqes!(ring, 2)
    @show res.user_data res.res
end
close(ring)

# Example 2: poll + linked timeout (timeout should fire if no data arrives).
rd, wr = Base.pipe()
ring = Ring(8)
try
    poll_sqe = sqe(ring)
    poll_sqe === nothing && error("no SQE available")
    prep_poll_add!(poll_sqe, Base.fd(rd), POLLIN)
    set_data!(poll_sqe, 10)
    submit_with_timeout!(ring, poll_sqe; timeout=0.05, timeout_user_data=11)
    for res in wait_cqes!(ring, 2)
        @show res.user_data res.res
    end
finally
    close(ring)
    close(rd)
    close(wr)
end
