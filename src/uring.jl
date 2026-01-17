const _U64 = LiburingC.__u64

@inline function _buf_ptr(buf::AbstractVector{UInt8})
    Base.iscontiguous(buf) || throw(ArgumentError("buffer must be contiguous; use copy(buf) or collect(buf) to materialize a contiguous buffer"))
    return pointer(buf)
end

"""
    as_contiguous(buf) -> Vector{UInt8}

Materialize `buf` as a contiguous `Vector{UInt8}` suitable for io_uring operations.
"""
as_contiguous(buf::AbstractVector{UInt8}) = buf isa Vector{UInt8} ? buf : collect(buf)

@inline function _check(rc::Integer, func::Symbol)
    rc < 0 && throw(SystemError(String(func), -rc))
    return rc
end

"""
    Ring

Owns an `io_uring` instance. Use [`Ring(entries; flags, params)`](@ref) to create
one and [`close!`](@ref) to release kernel resources.
"""
mutable struct Ring
    handle::Base.RefValue{LiburingC.io_uring}
    closed::Bool
end

"""
    Ring(entries; flags=0, params=nothing)

Create and initialize an io_uring instance. If `params` is provided, it must be
`Ref{LiburingC.io_uring_params}` and will be updated by liburing.
"""
function Ring(entries::Integer; flags::Integer=0, params::Union{Nothing, Ref{LiburingC.io_uring_params}}=nothing)
    ring_ref = Ref{LiburingC.io_uring}()
    if params === nothing
        _check(LiburingC.io_uring_queue_init(Cuint(entries), ring_ref, Cuint(flags)), :io_uring_queue_init)
    else
        _check(LiburingC.io_uring_queue_init_params(Cuint(entries), ring_ref, params), :io_uring_queue_init_params)
    end
    ring = Ring(ring_ref, false)
    finalizer(close!, ring)
    return ring
end

Base.cconvert(::Type{Ptr{LiburingC.io_uring}}, ring::Ring) = ring.handle
Base.unsafe_convert(::Type{Ptr{LiburingC.io_uring}}, ring::Ring) =
    Base.unsafe_convert(Ptr{LiburingC.io_uring}, ring.handle)

Base.isopen(ring::Ring) = !ring.closed

function close!(ring::Ring)
    ring.closed && return nothing
    LiburingC.io_uring_queue_exit(ring)
    ring.closed = true
    return nothing
end

Base.close(ring::Ring) = close!(ring)

"""
    SQE

Wrapper around a submission queue entry pointer.
"""
struct SQE
    ptr::Ptr{LiburingC.io_uring_sqe}
end

"""
    CQE

Wrapper around a completion queue entry pointer.
"""
struct CQE
    ptr::Ptr{LiburingC.io_uring_cqe}
end

function Base.getproperty(cqe::CQE, f::Symbol)
    f === :ptr && return getfield(cqe, :ptr)
    val = unsafe_load(cqe.ptr)
    f === :user_data && return val.user_data
    f === :res && return val.res
    f === :flags && return val.flags
    f === :big_cqe && return val.big_cqe
    return getfield(cqe, f)
end

"""
    sqe(ring) -> Union{SQE,Nothing}

Return an available submission queue entry, or `nothing` if the SQ ring is full.
"""
function sqe(ring::Ring)
    ptr = LiburingC.io_uring_get_sqe(ring)
    return ptr == C_NULL ? nothing : SQE(ptr)
end

function submit!(ring::Ring)
    return _check(LiburingC.io_uring_submit(ring), :io_uring_submit)
end

function submit_and_wait!(ring::Ring, min_complete::Integer)
    return _check(LiburingC.io_uring_submit_and_wait(ring, Cuint(min_complete)), :io_uring_submit_and_wait)
end

"""
    peek_cqes(ring; max=32) -> Vector{CQE}

Return up to `max` available CQEs without marking them seen.
"""
function peek_cqes(ring::Ring; max::Integer=32)
    max <= 0 && return CQE[]
    ptrs = Vector{Ptr{LiburingC.io_uring_cqe}}(undef, max)
    count = Int(LiburingC.io_uring_peek_batch_cqe(ring, ptrs, Cuint(max)))
    count == 0 && return CQE[]
    return [CQE(ptrs[i]) for i in 1:count]
end

"""
    drain_cqes!(ring; max=32) -> Int

Mark all available CQEs seen, returning the number drained.
"""
function drain_cqes!(ring::Ring; max::Integer=32)
    total = 0
    while true
        cqes = peek_cqes(ring; max=max)
        isempty(cqes) && break
        for cqe in cqes
            seen!(ring, cqe)
        end
        total += length(cqes)
    end
    return total
end

function wait_cqe!(ring::Ring)
    cqe_ref = Ref{Ptr{LiburingC.io_uring_cqe}}()
    _check(LiburingC.io_uring_wait_cqe(ring, cqe_ref), :io_uring_wait_cqe)
    return CQE(cqe_ref[])
end

function try_wait_cqe!(ring::Ring)
    cqe_ref = Ref{Ptr{LiburingC.io_uring_cqe}}()
    rc = LiburingC.io_uring_peek_cqe(ring, cqe_ref)
    rc == 0 && return CQE(cqe_ref[])
    rc == -Base.Libc.EAGAIN && return nothing
    _check(rc, :io_uring_peek_cqe)
    return nothing
end

function seen!(ring::Ring, cqe::CQE)
    LiburingC.io_uring_cqe_seen(ring, cqe.ptr)
    return nothing
end

function result(cqe::CQE; check::Bool=true)
    res = Int(cqe.res)
    if check && res < 0
        throw(SystemError("io_uring cqe", -res))
    end
    return res
end

function set_data!(sqe::SQE, data::Integer)
    LiburingC.io_uring_sqe_set_data64(sqe.ptr, _U64(data))
    return sqe
end

data64(cqe::CQE) = LiburingC.io_uring_cqe_get_data64(cqe.ptr)
data(cqe::CQE) = LiburingC.io_uring_cqe_get_data(cqe.ptr)

"""
    opcode_supported(ring, op) -> Bool

Return `true` if the opcode is supported by the current kernel for this ring.
"""
function opcode_supported(ring::Ring, op::Integer)
    probe = LiburingC.io_uring_get_probe_ring(ring)
    probe == C_NULL && return false
    supported = LiburingC.io_uring_opcode_supported(probe, Cint(op)) != 0
    LiburingC.io_uring_free_probe(probe)
    return supported
end

opcode_supported(ring::Ring, op::LiburingC.io_uring_op) =
    opcode_supported(ring, Integer(op))

"""
    ensure_opcode_supported(ring, op; name="") -> nothing

Throw a helpful error if the opcode is not supported.
"""
function ensure_opcode_supported(ring::Ring, op::Integer; name::AbstractString="")
    opcode_supported(ring, op) && return nothing
    label = isempty(name) ? string(op) : "$(name) (op=$(op))"
    throw(ArgumentError("io_uring opcode not supported by kernel: $(label)"))
end

ensure_opcode_supported(ring::Ring, op::LiburingC.io_uring_op; name::AbstractString="") =
    ensure_opcode_supported(ring, Integer(op); name=name)

"""
    prep_read!(sqe, fd, buf; offset=0)

Queue a read into `buf`. `buf` must be contiguous and kept alive until completion.
"""
function prep_read!(sqe::SQE, fd::Integer, buf::AbstractVector{UInt8}; offset::Integer=0)
    LiburingC.io_uring_prep_read(sqe.ptr, Cint(fd), _buf_ptr(buf), Cuint(length(buf)), _U64(offset))
    return sqe
end

"""
    prep_write!(sqe, fd, buf; offset=0)

Queue a write from `buf`. `buf` must be contiguous and kept alive until completion.
"""
function prep_write!(sqe::SQE, fd::Integer, buf::AbstractVector{UInt8}; offset::Integer=0)
    LiburingC.io_uring_prep_write(sqe.ptr, Cint(fd), _buf_ptr(buf), Cuint(length(buf)), _U64(offset))
    return sqe
end

"""
    read!(ring, fd, buf; offset=0) -> Int

Submit a single read and wait for completion, returning the result.
"""
function read!(ring::Ring, fd::Integer, buf::AbstractVector{UInt8}; offset::Integer=0)
    sqe = sqe(ring)
    sqe === nothing && throw(ArgumentError("no SQE available"))
    GC.@preserve buf begin
        prep_read!(sqe, fd, buf; offset=offset)
        submit_and_wait!(ring, 1)
        cqe = wait_cqe!(ring)
        res = result(cqe)
        seen!(ring, cqe)
        return res
    end
end

read!(ring::Ring, io::IO, buf::AbstractVector{UInt8}; offset::Integer=0) =
    read!(ring, Base.fd(io), buf; offset=offset)

"""
    write!(ring, fd, buf; offset=0) -> Int

Submit a single write and wait for completion, returning the result.
"""
function write!(ring::Ring, fd::Integer, buf::AbstractVector{UInt8}; offset::Integer=0)
    sqe = sqe(ring)
    sqe === nothing && throw(ArgumentError("no SQE available"))
    GC.@preserve buf begin
        prep_write!(sqe, fd, buf; offset=offset)
        submit_and_wait!(ring, 1)
        cqe = wait_cqe!(ring)
        res = result(cqe)
        seen!(ring, cqe)
        return res
    end
end

write!(ring::Ring, io::IO, buf::AbstractVector{UInt8}; offset::Integer=0) =
    write!(ring, Base.fd(io), buf; offset=offset)
