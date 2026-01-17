module Liburing

include("LiburingC.jl")
# Fix macro expansions that Clang.Generators can't represent cleanly.
if !isdefined(LiburingC, :IORING_ZCRX_AREA_MASK)
    @eval LiburingC const IORING_ZCRX_AREA_MASK = ~((__u64(1) << IORING_ZCRX_AREA_SHIFT) - 1)
    @eval LiburingC export IORING_ZCRX_AREA_MASK
end
if !isdefined(LiburingC, :LIBURING_UDATA_TIMEOUT)
    @eval LiburingC const LIBURING_UDATA_TIMEOUT = typemax(__u64)
end
using .LiburingC
export LiburingC

include("uring.jl")
export CQE,
    CqeResult,
    IOVec,
    Ring,
    SQE,
    Statx,
    StatxTimestamp,
    POLLERR,
    POLLHUP,
    POLLIN,
    POLLNVAL,
    POLLOUT,
    add_sqe_flags!,
    as_contiguous,
    async_sqe!,
    close_fd!,
    cqe_snapshot,
    cstr,
    data,
    data64,
    drain_cqes!,
    ensure_opcode_supported,
    fallocate!,
    fixed_file_sqe!,
    fsync!,
    kernel_timespec,
    link_sqe!,
    openat!,
    opcode_supported,
    peek_cqes,
    prep_cancel!,
    prep_cancel_fd!,
    prep_close!,
    prep_fallocate!,
    prep_fsync!,
    prep_openat!,
    prep_poll_add!,
    prep_poll_remove!,
    prep_read!,
    prep_readv!,
    prep_statx!,
    prep_timeout!,
    prep_timeout_remove!,
    prep_timeout_update!,
    prep_write!,
    prep_writev!,
    readv!,
    read!,
    result,
    drain_sqe!,
    seen!,
    set_sqe_flags!,
    set_data!,
    sqe,
    start_cqe_loop,
    statx!,
    submit!,
    submit_and_wait!,
    try_wait_cqe!,
    wait_cqe!,
    writev!,
    write!

end # module Liburing
