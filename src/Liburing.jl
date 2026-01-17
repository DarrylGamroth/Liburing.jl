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
    Ring,
    SQE,
    as_contiguous,
    data,
    data64,
    drain_cqes!,
    ensure_opcode_supported,
    opcode_supported,
    peek_cqes,
    prep_read!,
    prep_write!,
    read!,
    result,
    seen!,
    set_data!,
    sqe,
    submit!,
    submit_and_wait!,
    try_wait_cqe!,
    wait_cqe!,
    write!

end # module Liburing
