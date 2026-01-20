const _U64 = LiburingC.__u64
const _U32 = LiburingC.__u32
const _U16 = LiburingC.__u16
const _S32 = LiburingC.__s32

const POLLIN = 0x0001
const POLLOUT = 0x0004
const POLLERR = 0x0008
const POLLHUP = 0x0010
const POLLNVAL = 0x0020
const IORING_SETUP_IOPOLL = LiburingC.IORING_SETUP_IOPOLL
const IORING_SETUP_SQPOLL = LiburingC.IORING_SETUP_SQPOLL
const IORING_SETUP_SQ_AFF = LiburingC.IORING_SETUP_SQ_AFF
const IORING_SETUP_CQSIZE = LiburingC.IORING_SETUP_CQSIZE
const IORING_SETUP_CLAMP = LiburingC.IORING_SETUP_CLAMP
const IORING_SETUP_ATTACH_WQ = LiburingC.IORING_SETUP_ATTACH_WQ
const IORING_SETUP_R_DISABLED = LiburingC.IORING_SETUP_R_DISABLED
const IORING_SETUP_SUBMIT_ALL = LiburingC.IORING_SETUP_SUBMIT_ALL
const IORING_SETUP_COOP_TASKRUN = LiburingC.IORING_SETUP_COOP_TASKRUN
const IORING_SETUP_TASKRUN_FLAG = LiburingC.IORING_SETUP_TASKRUN_FLAG
const IORING_SETUP_SQE128 = LiburingC.IORING_SETUP_SQE128
const IORING_SETUP_CQE32 = LiburingC.IORING_SETUP_CQE32
const IORING_SETUP_SINGLE_ISSUER = LiburingC.IORING_SETUP_SINGLE_ISSUER
const IORING_SETUP_DEFER_TASKRUN = LiburingC.IORING_SETUP_DEFER_TASKRUN
const IORING_SETUP_NO_MMAP = LiburingC.IORING_SETUP_NO_MMAP
const IORING_SETUP_REGISTERED_FD_ONLY = LiburingC.IORING_SETUP_REGISTERED_FD_ONLY
const IORING_SETUP_NO_SQARRAY = LiburingC.IORING_SETUP_NO_SQARRAY
const IORING_SETUP_HYBRID_IOPOLL = LiburingC.IORING_SETUP_HYBRID_IOPOLL
const O_RDONLY = 0x0000
const O_WRONLY = 0x0001
const O_RDWR = 0x0002
const O_CREAT = 0x0040
const O_EXCL = 0x0080
const O_TRUNC = 0x0200
const O_APPEND = 0x0400
const O_NONBLOCK = 0x0800
const O_DSYNC = 0x1000
const O_DIRECT = 0x4000
const O_DIRECTORY = 0x10000
const O_NOFOLLOW = 0x20000
const O_LARGEFILE = 0x8000
const O_CLOEXEC = 0x80000
const __O_SYNC = 0x100000
const O_SYNC = __O_SYNC | O_DSYNC
const __O_TMPFILE = 0x400000
const O_TMPFILE = __O_TMPFILE | O_DIRECTORY
const AT_FDCWD = -100

import Dates

@inline function _iscontiguous(buf::AbstractVector{UInt8})
    if hasmethod(Base.iscontiguous, Tuple{typeof(buf)})
        return Base.iscontiguous(buf)
    end
    return buf isa StridedVector
end

@inline function _buf_ptr(buf::AbstractVector{UInt8})
    _iscontiguous(buf) || throw(ArgumentError("buffer must be contiguous; use copy(buf) or collect(buf) to materialize a contiguous buffer"))
    return pointer(buf)
end

"""
    as_contiguous(buf) -> Vector{UInt8}

Materialize `buf` as a contiguous `Vector{UInt8}` suitable for io_uring operations.
"""
as_contiguous(buf::AbstractVector{UInt8}) = buf isa Vector{UInt8} ? buf : collect(buf)

"""
    cstr(path) -> Vector{UInt8}

Return a NUL-terminated UTF-8 buffer for passing path strings to io_uring.
Keep the returned buffer alive until the operation completes.
"""
function cstr(path::AbstractString)
    buf = Vector{UInt8}(codeunits(path))
    push!(buf, 0x00)
    return buf
end

"""
    kernel_timespec(sec, nsec=0) -> LiburingC.__kernel_timespec
    kernel_timespec(timeout::Real) -> LiburingC.__kernel_timespec
    kernel_timespec(timeout::Dates.Period) -> LiburingC.__kernel_timespec

Construct a kernel timespec for timeout operations.
"""
kernel_timespec(sec::Integer, nsec::Integer=0) =
    LiburingC.__kernel_timespec(Int64(sec), Clonglong(nsec))

const _NS_PER_SEC = Int64(1_000_000_000)

@inline function _timespec_from_ns(ns::Integer)
    sec = ns ÷ _NS_PER_SEC
    nsec = ns % _NS_PER_SEC
    return kernel_timespec(sec, nsec)
end

kernel_timespec(timeout::Real) =
    _timespec_from_ns(round(Int64, timeout * _NS_PER_SEC))

kernel_timespec(timeout::Dates.Period) =
    _timespec_from_ns(Dates.value(convert(Dates.Nanosecond, timeout)))

struct TimeoutError <: Exception
    msg::String
end

TimeoutError(msg::AbstractString="io_uring wait timed out") = TimeoutError(String(msg))

Base.showerror(io::IO, err::TimeoutError) = print(io, err.msg)

struct IOVec
    base::Ptr{Cvoid}
    len::Csize_t
end

@inline function _iovecs(buffers::AbstractVector{<:AbstractVector{UInt8}})
    vecs = Vector{IOVec}(undef, length(buffers))
    for (i, buf) in pairs(buffers)
        vecs[i] = IOVec(_buf_ptr(buf), Csize_t(length(buf)))
    end
    return vecs
end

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
    UringFile

IO wrapper that associates a file descriptor with an io_uring ring.
"""
mutable struct UringFile <: IO
    ring::Ring
    fd::Cint
    closed::Bool
end

"""
    RingParams

Wrapper around `io_uring_params` for high-level configuration.
"""
struct RingParams
    ref::Base.RefValue{LiburingC.io_uring_params}
end

@inline function _zero_sq_offsets()
    return LiburingC.io_sqring_offsets(
        _U32(0), _U32(0), _U32(0), _U32(0), _U32(0), _U32(0), _U32(0), _U32(0), _U64(0)
    )
end

@inline function _zero_cq_offsets()
    return LiburingC.io_cqring_offsets(
        _U32(0), _U32(0), _U32(0), _U32(0), _U32(0), _U32(0), _U32(0), _U32(0), _U64(0)
    )
end

function _build_params(; flags::Integer=0, cq_entries::Integer=0, sq_thread_cpu::Integer=0, sq_thread_idle::Integer=0)
    return LiburingC.io_uring_params(
        _U32(0),
        _U32(cq_entries),
        _U32(flags),
        _U32(sq_thread_cpu),
        _U32(sq_thread_idle),
        _U32(0),
        _U32(0),
        (_U32(0), _U32(0), _U32(0)),
        _zero_sq_offsets(),
        _zero_cq_offsets(),
    )
end

"""
    ring_params(; sqpoll=false, sqpoll_idle_ms=0, sq_thread_cpu=nothing,
                 iopoll=false, cq_entries=0, flags=0) -> RingParams

Build high-level `io_uring_params` without touching `LiburingC` in user code.
"""
function ring_params(; sqpoll::Bool=false, sqpoll_idle_ms::Integer=0,
                     sq_thread_cpu::Union{Nothing, Integer}=nothing,
                     iopoll::Bool=false, cq_entries::Integer=0, flags::Integer=0)
    sqpoll_idle_ms < 0 && throw(ArgumentError("sqpoll_idle_ms must be >= 0"))
    cq_entries < 0 && throw(ArgumentError("cq_entries must be >= 0"))
    if sq_thread_cpu !== nothing && sq_thread_cpu < 0
        throw(ArgumentError("sq_thread_cpu must be >= 0"))
    end
    flags < 0 && throw(ArgumentError("flags must be >= 0"))

    setup_flags = _U32(flags)
    sqpoll && (setup_flags |= IORING_SETUP_SQPOLL)
    iopoll && (setup_flags |= IORING_SETUP_IOPOLL)
    if sq_thread_cpu !== nothing
        setup_flags |= IORING_SETUP_SQ_AFF
    end
    if cq_entries > 0
        setup_flags |= IORING_SETUP_CQSIZE
    end
    if sqpoll_idle_ms > 0 && (setup_flags & IORING_SETUP_SQPOLL) == 0
        throw(ArgumentError("sqpoll_idle_ms requires sqpoll=true or IORING_SETUP_SQPOLL in flags"))
    end
    if sq_thread_cpu !== nothing && (setup_flags & IORING_SETUP_SQPOLL) == 0
        throw(ArgumentError("sq_thread_cpu requires sqpoll=true or IORING_SETUP_SQPOLL in flags"))
    end

    params = _build_params(
        flags=setup_flags,
        cq_entries=cq_entries,
        sq_thread_cpu=sq_thread_cpu === nothing ? 0 : sq_thread_cpu,
        sq_thread_idle=sqpoll_idle_ms,
    )
    return RingParams(Ref(params))
end

"""
    Ring(entries; flags=0, params=nothing, sqpoll=false, sqpoll_idle_ms=0,
         sq_thread_cpu=nothing, iopoll=false, cq_entries=0)

Create and initialize an io_uring instance. If `params` is provided, it must be
`Ref{LiburingC.io_uring_params}` or `RingParams` and will be updated by liburing.
"""
function Ring(entries::Integer; flags::Integer=0,
              params::Union{Nothing, RingParams, Ref{LiburingC.io_uring_params}}=nothing,
              sqpoll::Bool=false, sqpoll_idle_ms::Integer=0,
              sq_thread_cpu::Union{Nothing, Integer}=nothing,
              iopoll::Bool=false, cq_entries::Integer=0)
    use_params = sqpoll || iopoll || cq_entries != 0 || sq_thread_cpu !== nothing || sqpoll_idle_ms != 0
    if params !== nothing && use_params
        throw(ArgumentError("params cannot be combined with sqpoll/iopoll/cq_entries keywords"))
    end
    if params === nothing && use_params
        params = ring_params(
            sqpoll=sqpoll,
            sqpoll_idle_ms=sqpoll_idle_ms,
            sq_thread_cpu=sq_thread_cpu,
            iopoll=iopoll,
            cq_entries=cq_entries,
            flags=flags,
        )
    end
    ring_ref = Ref{LiburingC.io_uring}()
    if params === nothing
        _check(LiburingC.io_uring_queue_init(Cuint(entries), ring_ref, Cuint(flags)), :io_uring_queue_init)
    else
        params_ref = params isa RingParams ? params.ref : params
        _check(LiburingC.io_uring_queue_init_params(Cuint(entries), ring_ref, params_ref), :io_uring_queue_init_params)
    end
    ring = Ring(ring_ref, false)
    finalizer(close!, ring)
    return ring
end

function UringFile(ring::Ring, fd::Integer)
    io = UringFile(ring, Cint(fd), false)
    finalizer(close, io)
    return io
end

Base.cconvert(::Type{Ptr{LiburingC.io_uring}}, ring::Ring) = ring.handle
Base.unsafe_convert(::Type{Ptr{LiburingC.io_uring}}, ring::Ring) =
    Base.unsafe_convert(Ptr{LiburingC.io_uring}, ring.handle)

Base.isopen(ring::Ring) = !ring.closed

Base.isopen(io::UringFile) = !io.closed

function close!(ring::Ring)
    ring.closed && return nothing
    LiburingC.io_uring_queue_exit(ring)
    ring.closed = true
    return nothing
end

Base.close(ring::Ring) = close!(ring)

function Base.close(io::UringFile)
    io.closed && return nothing
    isopen(io.ring) && close_fd!(io.ring, io.fd)
    io.closed = true
    return nothing
end

Base.fd(io::UringFile) = io.fd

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

struct CqeResult
    user_data::UInt64
    res::Int32
    flags::UInt32
end

struct CompletionStream
    ring::Ring
end

struct StatxTimestamp
    tv_sec::Int64
    tv_nsec::_U32
    __reserved::_S32
end

struct Statx
    stx_mask::_U32
    stx_blksize::_U32
    stx_attributes::UInt64
    stx_nlink::_U32
    stx_uid::_U32
    stx_gid::_U32
    stx_mode::_U16
    __spare0::NTuple{1, _U16}
    stx_ino::UInt64
    stx_size::UInt64
    stx_blocks::UInt64
    stx_attributes_mask::UInt64
    stx_atime::StatxTimestamp
    stx_btime::StatxTimestamp
    stx_ctime::StatxTimestamp
    stx_mtime::StatxTimestamp
    stx_rdev_major::_U32
    stx_rdev_minor::_U32
    stx_dev_major::_U32
    stx_dev_minor::_U32
    stx_mnt_id::UInt64
    stx_dio_mem_align::UInt64
    stx_dio_offset_align::UInt64
    __spare3::NTuple{12, UInt64}
end

mutable struct UserDataRegistry
    next::UInt64
    items::Dict{UInt64, Any}
end

UserDataRegistry() = UserDataRegistry(1, Dict{UInt64, Any}())

Base.getindex(registry::UserDataRegistry, id::Integer) =
    registry.items[UInt64(id)]

Base.setindex!(registry::UserDataRegistry, value, id::Integer) =
    (registry.items[UInt64(id)] = value)

Base.pop!(registry::UserDataRegistry, id::Integer, default=nothing) =
    pop!(registry.items, UInt64(id), default)

Base.haskey(registry::UserDataRegistry, id::Integer) =
    haskey(registry.items, UInt64(id))

Base.length(registry::UserDataRegistry) = length(registry.items)

function register_userdata!(registry::UserDataRegistry, value)
    id = registry.next
    registry.next += 1
    registry.items[id] = value
    return id
end

function peek_userdata(registry::UserDataRegistry, id::UInt64)
    return get(registry.items, id, nothing)
end

function take_userdata!(registry::UserDataRegistry, id::UInt64)
    return pop!(registry.items, id, nothing)
end

function set_data!(sqe::SQE, registry::UserDataRegistry, value)
    id = register_userdata!(registry, value)
    set_data!(sqe, id)
    return id
end

take_userdata!(registry::UserDataRegistry, cqe::CQE) = take_userdata!(registry, UInt64(data64(cqe)))

mutable struct RegisteredBuffers
    ring::Ring
    buffers::Vector{AbstractVector{UInt8}}
    iovecs::Vector{IOVec}
    active::Bool
end

mutable struct RegisteredFiles
    ring::Ring
    fds::Vector{Cint}
    active::Bool
end

mutable struct BufRing
    ring::Ring
    ptr::Ptr{LiburingC.io_uring_buf_ring}
    entries::UInt32
    group::Int32
    closed::Bool
    buffers::Dict{UInt16, AbstractVector{UInt8}}
end

Base.isopen(reg::RegisteredBuffers) = reg.active
Base.isopen(reg::RegisteredFiles) = reg.active

Base.close(reg::RegisteredBuffers) = unregister_buffers!(reg)
Base.close(reg::RegisteredFiles) = unregister_files!(reg)

Base.isopen(br::BufRing) = !br.closed
Base.close(br::BufRing) = close!(br)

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

"""
    drain_results!(ring; max=32) -> Vector{CqeResult}

Drain available CQEs, snapshot them, mark them seen, and return the results.
"""
function drain_results!(ring::Ring; max::Integer=32)
    results = CqeResult[]
    while true
        cqes = peek_cqes(ring; max=max)
        isempty(cqes) && break
        for cqe in cqes
            push!(results, cqe_snapshot(cqe))
            seen!(ring, cqe)
        end
    end
    return results
end

"""
    wait_cqe!(ring; timeout=nothing) -> CQE

Wait for a CQE. If `timeout` is provided (seconds or `Dates.Period`), throw
`TimeoutError` on expiry.
"""
function wait_cqe!(ring::Ring; timeout=nothing)
    cqe_ref = Ref{Ptr{LiburingC.io_uring_cqe}}()
    if timeout === nothing
        _check(LiburingC.io_uring_wait_cqe(ring, cqe_ref), :io_uring_wait_cqe)
    else
        ts = Ref(kernel_timespec(timeout))
        rc = LiburingC.io_uring_wait_cqe_timeout(ring, cqe_ref, ts)
        if rc == -Base.Libc.ETIME || rc == -Base.Libc.ETIMEDOUT
            throw(TimeoutError())
        end
        _check(rc, :io_uring_wait_cqe_timeout)
    end
    return CQE(cqe_ref[])
end

"""
    wait_cqes!(ring, count) -> Vector{CqeResult}

Wait for `count` CQEs, snapshot them, mark them seen, and return the results.
"""
function wait_cqes!(ring::Ring, count::Integer)
    results = Vector{CqeResult}(undef, count)
    for i in 1:count
        cqe = wait_cqe!(ring)
        results[i] = cqe_snapshot(cqe)
        seen!(ring, cqe)
    end
    return results
end

"""
    submit_and_wait_cqes!(ring, count) -> Vector{CqeResult}

Submit queued SQEs and wait for `count` CQEs.
"""
function submit_and_wait_cqes!(ring::Ring, count::Integer)
    submit!(ring)
    return wait_cqes!(ring, count)
end

"""
    submit_with_timeout!(ring, sqe; timeout, timeout_flags=0, timeout_user_data=nothing) -> SQE

Link a timeout to `sqe`, enqueue the timeout SQE, and submit both operations.
Returns the timeout SQE.
"""
function submit_with_timeout!(ring::Ring, sqe_entry::SQE; timeout, timeout_flags::Integer=0,
                              timeout_user_data::Union{Nothing, Integer}=nothing)
    add_sqe_flags!(sqe_entry, LiburingC.IOSQE_IO_LINK)
    timeout_sqe = sqe(ring)
    timeout_sqe === nothing && throw(ArgumentError("no SQE available for timeout"))
    ts = Ref(kernel_timespec(timeout))
    prep_link_timeout!(timeout_sqe, ts; flags=timeout_flags)
    if timeout_user_data !== nothing
        set_data!(timeout_sqe, timeout_user_data)
    end
    GC.@preserve ts begin
        submit!(ring)
    end
    return timeout_sqe
end

"""
    try_wait_cqe!(ring; timeout=nothing) -> Union{CQE, Nothing}

Non-throwing CQE retrieval. Returns `nothing` if no CQE is available or if the
timeout expires.
"""
function try_wait_cqe!(ring::Ring; timeout=nothing)
    cqe_ref = Ref{Ptr{LiburingC.io_uring_cqe}}()
    if timeout === nothing
        rc = LiburingC.io_uring_peek_cqe(ring, cqe_ref)
        rc == 0 && return CQE(cqe_ref[])
        rc == -Base.Libc.EAGAIN && return nothing
        _check(rc, :io_uring_peek_cqe)
        return nothing
    end
    ts = Ref(kernel_timespec(timeout))
    rc = LiburingC.io_uring_wait_cqe_timeout(ring, cqe_ref, ts)
    if rc == -Base.Libc.ETIME || rc == -Base.Libc.ETIMEDOUT
        return nothing
    end
    _check(rc, :io_uring_wait_cqe_timeout)
    return CQE(cqe_ref[])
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

function set_sqe_flags!(sqe::SQE, flags::Integer)
    LiburingC.io_uring_sqe_set_flags(sqe.ptr, Cuint(flags))
    return sqe
end

function add_sqe_flags!(sqe::SQE, flags::Integer)
    cur = unsafe_load(getproperty(sqe.ptr, :flags))
    unsafe_store!(getproperty(sqe.ptr, :flags), cur | UInt8(flags))
    return sqe
end

link_sqe!(sqe::SQE) = add_sqe_flags!(sqe, LiburingC.IOSQE_IO_LINK)
drain_sqe!(sqe::SQE) = add_sqe_flags!(sqe, LiburingC.IOSQE_IO_DRAIN)
async_sqe!(sqe::SQE) = add_sqe_flags!(sqe, LiburingC.IOSQE_ASYNC)
fixed_file_sqe!(sqe::SQE) = add_sqe_flags!(sqe, LiburingC.IOSQE_FIXED_FILE)

data64(cqe::CQE) = LiburingC.io_uring_cqe_get_data64(cqe.ptr)
data(cqe::CQE) = LiburingC.io_uring_cqe_get_data(cqe.ptr)

"""
    cqe_snapshot(cqe) -> CqeResult

Copy CQE fields into a standalone result value.
"""
cqe_snapshot(cqe::CQE) = CqeResult(UInt64(cqe.user_data), Int32(cqe.res), UInt32(cqe.flags))

"""
    start_cqe_loop(ring; channel_size=32) -> (Channel{CqeResult}, Task)

Start a background task that waits for CQEs, snapshots them, marks them seen,
and forwards results onto a channel.
"""
function start_cqe_loop(ring::Ring; channel_size::Integer=32)
    channel = Channel{CqeResult}(channel_size)
    task = @async begin
        try
            while isopen(ring)
                cqe = wait_cqe!(ring)
                snapshot = cqe_snapshot(cqe)
                seen!(ring, cqe)
                put!(channel, snapshot)
            end
        finally
            close(channel)
        end
    end
    return channel, task
end

completions(ring::Ring) = CompletionStream(ring)

function Base.iterate(stream::CompletionStream, state=nothing)
    isopen(stream.ring) || return nothing
    cqe = wait_cqe!(stream.ring)
    snapshot = cqe_snapshot(cqe)
    seen!(stream.ring, cqe)
    return snapshot, nothing
end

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

function register_buffers!(ring::Ring, buffers::AbstractVector{<:AbstractVector{UInt8}})
    iovecs = _iovecs(buffers)
    _check(LiburingC.io_uring_register_buffers(ring, pointer(iovecs), Cuint(length(iovecs))), :io_uring_register_buffers)
    reg = RegisteredBuffers(ring, collect(buffers), iovecs, true)
    finalizer(unregister_buffers!, reg)
    return reg
end

function unregister_buffers!(reg::RegisteredBuffers)
    reg.active || return nothing
    _check(LiburingC.io_uring_unregister_buffers(reg.ring), :io_uring_unregister_buffers)
    reg.active = false
    return nothing
end

function register_files!(ring::Ring, fds::AbstractVector{<:Integer})
    cfds = Cint.(fds)
    _check(LiburingC.io_uring_register_files(ring, pointer(cfds), Cuint(length(cfds))), :io_uring_register_files)
    reg = RegisteredFiles(ring, cfds, true)
    finalizer(unregister_files!, reg)
    return reg
end

register_files!(ring::Ring, fds::AbstractVector{<:Base.Libc.RawFD}) =
    register_files!(ring, Cint[Base.cconvert(Cint, fd) for fd in fds])

function unregister_files!(reg::RegisteredFiles)
    reg.active || return nothing
    _check(LiburingC.io_uring_unregister_files(reg.ring), :io_uring_unregister_files)
    reg.active = false
    return nothing
end

"""
    setup_buf_ring(ring, entries, group; flags=0) -> BufRing

Create and register a buffer ring.
"""
function setup_buf_ring(ring::Ring, entries::Integer, group::Integer; flags::Integer=0)
    err = Ref{Cint}(0)
    ptr = LiburingC.io_uring_setup_buf_ring(ring, Cuint(entries), Cint(group), Cuint(flags), err)
    ptr == C_NULL && throw(SystemError("io_uring_setup_buf_ring", err[]))
    br = BufRing(ring, ptr, UInt32(entries), Int32(group), false, Dict{UInt16, AbstractVector{UInt8}}())
    finalizer(close!, br)
    return br
end

function close!(br::BufRing)
    (br.closed || !isopen(br.ring)) && return nothing
    _check(LiburingC.io_uring_free_buf_ring(br.ring, br.ptr, Cuint(br.entries), Cint(br.group)), :io_uring_free_buf_ring)
    br.closed = true
    empty!(br.buffers)
    return nothing
end

function buf_ring_add!(br::BufRing, buf::AbstractVector{UInt8}, bid::Integer; offset::Integer=0)
    mask = LiburingC.io_uring_buf_ring_mask(_U32(br.entries))
    LiburingC.io_uring_buf_ring_add(br.ptr, _buf_ptr(buf), Cuint(length(buf)), Cushort(bid), mask, Cint(offset))
    br.buffers[UInt16(bid)] = buf
    return br
end

function buf_ring_advance!(br::BufRing, count::Integer)
    LiburingC.io_uring_buf_ring_advance(br.ptr, Cint(count))
    return br
end

function buf_ring_cq_advance!(ring::Ring, br::BufRing, count::Integer)
    LiburingC.io_uring_buf_ring_cq_advance(ring, br.ptr, Cint(count))
    return br
end

function buf_ring_available(ring::Ring, br::BufRing)
    return Int(LiburingC.io_uring_buf_ring_available(ring, br.ptr, Cushort(br.group)))
end

function select_buffer!(sqe::SQE, group::Integer)
    add_sqe_flags!(sqe, LiburingC.IOSQE_BUFFER_SELECT)
    unsafe_store!(getproperty(sqe.ptr, :buf_group), _U16(group))
    return sqe
end

"""
    prep_read!(sqe, fd, buf; offset=0)

Queue a read into `buf`. `buf` must be contiguous and kept alive until completion.
"""
function prep_read!(sqe::SQE, fd::Integer, buf::AbstractVector{UInt8}; offset::Integer=0)
    LiburingC.io_uring_prep_read(sqe.ptr, Cint(fd), _buf_ptr(buf), Cuint(length(buf)), _U64(offset))
    return sqe
end

"""
    prep_readv!(sqe, fd, bufs; offset=0) -> Vector{IOVec}

Queue a vectored read into `bufs`. Returns the iovec array which must be kept
alive along with the buffers until completion.
"""
function prep_readv!(sqe::SQE, fd::Integer, bufs::AbstractVector{<:AbstractVector{UInt8}}; offset::Integer=0)
    iovecs = _iovecs(bufs)
    LiburingC.io_uring_prep_readv(sqe.ptr, Cint(fd), pointer(iovecs), Cuint(length(iovecs)), _U64(offset))
    return iovecs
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
    prep_writev!(sqe, fd, bufs; offset=0) -> Vector{IOVec}

Queue a vectored write from `bufs`. Returns the iovec array which must be kept
alive along with the buffers until completion.
"""
function prep_writev!(sqe::SQE, fd::Integer, bufs::AbstractVector{<:AbstractVector{UInt8}}; offset::Integer=0)
    iovecs = _iovecs(bufs)
    LiburingC.io_uring_prep_writev(sqe.ptr, Cint(fd), pointer(iovecs), Cuint(length(iovecs)), _U64(offset))
    return iovecs
end

"""
    prep_read_fixed!(sqe, fd, buf; offset=0, buf_index)

Queue a read into a registered buffer. `buf_index` is zero-based and must
match the index used when registering buffers.
"""
function prep_read_fixed!(sqe::SQE, fd::Integer, buf::AbstractVector{UInt8}; offset::Integer=0, buf_index::Integer)
    buf_index < 0 && throw(ArgumentError("buf_index must be >= 0"))
    LiburingC.io_uring_prep_read_fixed(
        sqe.ptr,
        Cint(fd),
        _buf_ptr(buf),
        Cuint(length(buf)),
        _U64(offset),
        Cint(buf_index),
    )
    return sqe
end

"""
    prep_read_fixed!(sqe, fd, reg::RegisteredBuffers; offset=0, buf_index, len=length(buf))

Queue a read into a registered buffer referenced by `buf_index` (zero-based).
"""
function prep_read_fixed!(sqe::SQE, fd::Integer, reg::RegisteredBuffers; offset::Integer=0,
                          buf_index::Integer, len::Union{Nothing, Integer}=nothing)
    buf_index < 0 && throw(ArgumentError("buf_index must be >= 0"))
    idx = buf_index + 1
    idx > length(reg.buffers) && throw(ArgumentError("buf_index out of range"))
    buf = reg.buffers[idx]
    nbytes = len === nothing ? length(buf) : len
    nbytes < 0 && throw(ArgumentError("len must be >= 0"))
    LiburingC.io_uring_prep_read_fixed(
        sqe.ptr,
        Cint(fd),
        _buf_ptr(buf),
        Cuint(nbytes),
        _U64(offset),
        Cint(buf_index),
    )
    return sqe
end

"""
    prep_write_fixed!(sqe, fd, buf; offset=0, buf_index)

Queue a write from a registered buffer. `buf_index` is zero-based and must
match the index used when registering buffers.
"""
function prep_write_fixed!(sqe::SQE, fd::Integer, buf::AbstractVector{UInt8}; offset::Integer=0, buf_index::Integer)
    buf_index < 0 && throw(ArgumentError("buf_index must be >= 0"))
    LiburingC.io_uring_prep_write_fixed(
        sqe.ptr,
        Cint(fd),
        _buf_ptr(buf),
        Cuint(length(buf)),
        _U64(offset),
        Cint(buf_index),
    )
    return sqe
end

"""
    prep_write_fixed!(sqe, fd, reg::RegisteredBuffers; offset=0, buf_index, len=length(buf))

Queue a write from a registered buffer referenced by `buf_index` (zero-based).
"""
function prep_write_fixed!(sqe::SQE, fd::Integer, reg::RegisteredBuffers; offset::Integer=0,
                           buf_index::Integer, len::Union{Nothing, Integer}=nothing)
    buf_index < 0 && throw(ArgumentError("buf_index must be >= 0"))
    idx = buf_index + 1
    idx > length(reg.buffers) && throw(ArgumentError("buf_index out of range"))
    buf = reg.buffers[idx]
    nbytes = len === nothing ? length(buf) : len
    nbytes < 0 && throw(ArgumentError("len must be >= 0"))
    LiburingC.io_uring_prep_write_fixed(
        sqe.ptr,
        Cint(fd),
        _buf_ptr(buf),
        Cuint(nbytes),
        _U64(offset),
        Cint(buf_index),
    )
    return sqe
end

"""
    prep_openat!(sqe, dfd, path; flags=0, mode=0) -> Vector{UInt8}

Queue an openat operation. Returns a NUL-terminated path buffer that must be
kept alive until completion.
"""
function prep_openat!(sqe::SQE, dfd::Integer, path::AbstractString; flags::Integer=0, mode::Integer=0)
    buf = cstr(path)
    return prep_openat!(sqe, dfd, buf; flags=flags, mode=mode)
end

function prep_openat!(sqe::SQE, dfd::Integer, path::Vector{UInt8}; flags::Integer=0, mode::Integer=0)
    path[end] == 0x00 || throw(ArgumentError("path must be NUL-terminated"))
    LiburingC.io_uring_prep_openat(sqe.ptr, Cint(dfd), pointer(path), Cint(flags), LiburingC.mode_t(mode))
    return path
end

"""
    prep_close!(sqe, fd)

Queue a close operation for `fd`.
"""
function prep_close!(sqe::SQE, fd::Integer)
    LiburingC.io_uring_prep_close(sqe.ptr, Cint(fd))
    return sqe
end

"""
    prep_fsync!(sqe, fd; flags=0)

Queue an fsync operation for `fd`.
"""
function prep_fsync!(sqe::SQE, fd::Integer; flags::Integer=0)
    LiburingC.io_uring_prep_fsync(sqe.ptr, Cint(fd), Cuint(flags))
    return sqe
end

"""
    prep_nop!(sqe)

Queue a no-op request.
"""
function prep_nop!(sqe::SQE)
    LiburingC.io_uring_prep_nop(sqe.ptr)
    return sqe
end

"""
    prep_fallocate!(sqe, fd; mode=0, offset=0, length=0)

Queue a fallocate operation for `fd`.
"""
function prep_fallocate!(sqe::SQE, fd::Integer; mode::Integer=0, offset::Integer=0, length::Integer=0)
    LiburingC.io_uring_prep_fallocate(sqe.ptr, Cint(fd), Cint(mode), _U64(offset), _U64(length))
    return sqe
end

"""
    prep_statx!(sqe, dfd, path, statx; flags=0, mask=0) -> Vector{UInt8}

Queue a statx operation. Returns a NUL-terminated path buffer that must be kept
alive until completion.
"""
function prep_statx!(sqe::SQE, dfd::Integer, path::AbstractString, statx::Ref{Statx}; flags::Integer=0, mask::Integer=0)
    buf = cstr(path)
    return prep_statx!(sqe, dfd, buf, statx; flags=flags, mask=mask)
end

function prep_statx!(sqe::SQE, dfd::Integer, path::Vector{UInt8}, statx::Ref{Statx}; flags::Integer=0, mask::Integer=0)
    path[end] == 0x00 || throw(ArgumentError("path must be NUL-terminated"))
    LiburingC.io_uring_prep_statx(sqe.ptr, Cint(dfd), pointer(path), Cint(flags), Cuint(mask), statx)
    return path
end

"""
    prep_poll_add!(sqe, fd, mask)

Queue a poll add operation for `fd` with the given poll mask.
"""
function prep_poll_add!(sqe::SQE, fd::Integer, mask::Integer)
    LiburingC.io_uring_prep_poll_add(sqe.ptr, Cint(fd), Cuint(mask))
    return sqe
end

"""
    poll_flags!(sqe, flags)

Set poll-add flags (stored in `sqe.len`).
"""
function poll_flags!(sqe::SQE, flags::Integer)
    unsafe_store!(getproperty(sqe.ptr, :len), _U32(flags))
    return sqe
end

"""
    poll_multishot!(sqe)

Enable multishot polling on a prepared poll SQE.
"""
function poll_multishot!(sqe::SQE)
    cur = unsafe_load(getproperty(sqe.ptr, :len))
    unsafe_store!(getproperty(sqe.ptr, :len), cur | _U32(LiburingC.IORING_POLL_ADD_MULTI))
    return sqe
end

"""
    prep_poll_remove!(sqe, user_data)

Queue a poll remove operation that matches the given user_data.
"""
function prep_poll_remove!(sqe::SQE, user_data::Integer)
    LiburingC.io_uring_prep_poll_remove(sqe.ptr, _U64(user_data))
    return sqe
end

"""
    prep_timeout!(sqe, ts; count=0, flags=0)

Queue a timeout operation. `ts` is a `Ref{LiburingC.__kernel_timespec}`.
"""
function prep_timeout!(sqe::SQE, ts::Ref{LiburingC.__kernel_timespec}; count::Integer=0, flags::Integer=0)
    LiburingC.io_uring_prep_timeout(sqe.ptr, ts, Cuint(count), Cuint(flags))
    return sqe
end

function prep_timeout!(sqe::SQE, timeout::Union{Real, Dates.Period}; count::Integer=0, flags::Integer=0)
    ts = Ref(kernel_timespec(timeout))
    prep_timeout!(sqe, ts; count=count, flags=flags)
    return ts
end

"""
    prep_link_timeout!(sqe, ts; flags=0)

Queue a linked timeout that will apply to the previous SQE in a chain.
"""
function prep_link_timeout!(sqe::SQE, ts::Ref{LiburingC.__kernel_timespec}; flags::Integer=0)
    LiburingC.io_uring_prep_link_timeout(sqe.ptr, ts, Cuint(flags))
    return sqe
end

function prep_link_timeout!(sqe::SQE, timeout::Union{Real, Dates.Period}; flags::Integer=0)
    ts = Ref(kernel_timespec(timeout))
    prep_link_timeout!(sqe, ts; flags=flags)
    return ts
end

"""
    prep_timeout_remove!(sqe, user_data; flags=0)

Queue a timeout removal operation matching the given user_data.
"""
function prep_timeout_remove!(sqe::SQE, user_data::Integer; flags::Integer=0)
    LiburingC.io_uring_prep_timeout_remove(sqe.ptr, _U64(user_data), Cuint(flags))
    return sqe
end

"""
    prep_timeout_update!(sqe, ts, user_data; flags=0)

Queue a timeout update operation.
"""
function prep_timeout_update!(sqe::SQE, ts::Ref{LiburingC.__kernel_timespec}, user_data::Integer; flags::Integer=0)
    LiburingC.io_uring_prep_timeout_update(sqe.ptr, ts, _U64(user_data), Cuint(flags))
    return sqe
end

"""
    prep_cancel!(sqe, user_data; flags=0)

Queue a cancellation operation for the given user_data.
"""
function prep_cancel!(sqe::SQE, user_data::Integer; flags::Integer=0)
    LiburingC.io_uring_prep_cancel64(sqe.ptr, _U64(user_data), Cint(flags))
    return sqe
end

"""
    prep_cancel_fd!(sqe, fd; flags=0)

Queue a cancellation operation for all requests matching `fd`.
"""
function prep_cancel_fd!(sqe::SQE, fd::Integer; flags::Integer=0)
    LiburingC.io_uring_prep_cancel_fd(sqe.ptr, Cint(fd), Cuint(flags))
    return sqe
end

"""
    read!(ring, fd, buf; offset=0) -> Int

Submit a single read and wait for completion, returning the result.
"""
function read!(ring::Ring, fd::Integer, buf::AbstractVector{UInt8}; offset::Integer=0)
    sqe_entry = sqe(ring)
    sqe_entry === nothing && throw(ArgumentError("no SQE available"))
    GC.@preserve buf begin
        prep_read!(sqe_entry, fd, buf; offset=offset)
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
    sqe_entry = sqe(ring)
    sqe_entry === nothing && throw(ArgumentError("no SQE available"))
    GC.@preserve buf begin
        prep_write!(sqe_entry, fd, buf; offset=offset)
        submit_and_wait!(ring, 1)
        cqe = wait_cqe!(ring)
        res = result(cqe)
        seen!(ring, cqe)
        return res
    end
end

write!(ring::Ring, io::IO, buf::AbstractVector{UInt8}; offset::Integer=0) =
    write!(ring, Base.fd(io), buf; offset=offset)

Base.read!(io::UringFile, buf::StridedVector{UInt8}) =
    read!(io.ring, io.fd, buf; offset=0)

Base.read!(io::UringFile, buf::AbstractVector{UInt8}) =
    read!(io.ring, io.fd, buf; offset=0)

Base.read!(io::UringFile, bufs::AbstractVector{<:AbstractVector{UInt8}}) =
    read!(io.ring, io.fd, bufs; offset=0)

Base.write(io::UringFile, buf::AbstractVector{UInt8}) =
    write!(io.ring, io.fd, buf; offset=0)

Base.write(io::UringFile, bufs::AbstractVector{<:AbstractVector{UInt8}}) =
    write!(io.ring, io.fd, bufs; offset=0)

"""
    read!(ring, fd, bufs; offset=0) -> Int

Submit a single vectored read and wait for completion.
"""
function read!(ring::Ring, fd::Integer, bufs::AbstractVector{<:AbstractVector{UInt8}}; offset::Integer=0)
    sqe_entry = sqe(ring)
    sqe_entry === nothing && throw(ArgumentError("no SQE available"))
    iovecs = prep_readv!(sqe_entry, fd, bufs; offset=offset)
    GC.@preserve bufs iovecs begin
        submit_and_wait!(ring, 1)
        cqe = wait_cqe!(ring)
        res = result(cqe)
        seen!(ring, cqe)
        return res
    end
end

read!(ring::Ring, io::IO, bufs::AbstractVector{<:AbstractVector{UInt8}}; offset::Integer=0) =
    read!(ring, Base.fd(io), bufs; offset=offset)

"""
    write!(ring, fd, bufs; offset=0) -> Int

Submit a single vectored write and wait for completion.
"""
function write!(ring::Ring, fd::Integer, bufs::AbstractVector{<:AbstractVector{UInt8}}; offset::Integer=0)
    sqe_entry = sqe(ring)
    sqe_entry === nothing && throw(ArgumentError("no SQE available"))
    iovecs = prep_writev!(sqe_entry, fd, bufs; offset=offset)
    GC.@preserve bufs iovecs begin
        submit_and_wait!(ring, 1)
        cqe = wait_cqe!(ring)
        res = result(cqe)
        seen!(ring, cqe)
        return res
    end
end

write!(ring::Ring, io::IO, bufs::AbstractVector{<:AbstractVector{UInt8}}; offset::Integer=0) =
    write!(ring, Base.fd(io), bufs; offset=offset)

readv!(ring::Ring, fd::Integer, bufs::AbstractVector{<:AbstractVector{UInt8}}; offset::Integer=0) =
    read!(ring, fd, bufs; offset=offset)

writev!(ring::Ring, fd::Integer, bufs::AbstractVector{<:AbstractVector{UInt8}}; offset::Integer=0) =
    write!(ring, fd, bufs; offset=offset)

"""
    openat!(ring, dfd, path; flags=0, mode=0) -> Int

Submit a single openat request and wait for completion, returning the new fd.
"""
function openat!(ring::Ring, dfd::Integer, path::AbstractString; flags::Integer=0, mode::Integer=0)
    sqe_entry = sqe(ring)
    sqe_entry === nothing && throw(ArgumentError("no SQE available"))
    pathbuf = prep_openat!(sqe_entry, dfd, path; flags=flags, mode=mode)
    GC.@preserve pathbuf begin
        submit_and_wait!(ring, 1)
        cqe = wait_cqe!(ring)
        fd = result(cqe)
        seen!(ring, cqe)
        return fd
    end
end

function Base.open(ring::Ring, path::AbstractString; flags::Integer=0, mode::Integer=0, dfd::Integer=AT_FDCWD)
    fd = openat!(ring, dfd, path; flags=flags, mode=mode)
    return UringFile(ring, fd)
end

function Base.open(f::Function, ring::Ring, path::AbstractString; kwargs...)
    io = Base.open(ring, path; kwargs...)
    try
        return f(io)
    finally
        close(io)
    end
end

"""
    close_fd!(ring, fd) -> Int

Submit a close request and wait for completion.
"""
function close_fd!(ring::Ring, fd::Integer)
    sqe_entry = sqe(ring)
    sqe_entry === nothing && throw(ArgumentError("no SQE available"))
    prep_close!(sqe_entry, fd)
    submit_and_wait!(ring, 1)
    cqe = wait_cqe!(ring)
    res = result(cqe)
    seen!(ring, cqe)
    return res
end

"""
    fsync!(ring, fd; flags=0) -> Int

Submit an fsync request and wait for completion.
"""
function fsync!(ring::Ring, fd::Integer; flags::Integer=0)
    sqe_entry = sqe(ring)
    sqe_entry === nothing && throw(ArgumentError("no SQE available"))
    prep_fsync!(sqe_entry, fd; flags=flags)
    submit_and_wait!(ring, 1)
    cqe = wait_cqe!(ring)
    res = result(cqe)
    seen!(ring, cqe)
    return res
end

"""
    fallocate!(ring, fd; mode=0, offset=0, length=0) -> Int

Submit a fallocate request and wait for completion.
"""
function fallocate!(ring::Ring, fd::Integer; mode::Integer=0, offset::Integer=0, length::Integer=0)
    sqe_entry = sqe(ring)
    sqe_entry === nothing && throw(ArgumentError("no SQE available"))
    prep_fallocate!(sqe_entry, fd; mode=mode, offset=offset, length=length)
    submit_and_wait!(ring, 1)
    cqe = wait_cqe!(ring)
    res = result(cqe)
    seen!(ring, cqe)
    return res
end

"""
    statx!(ring, dfd, path, statx; flags=0, mask=0) -> Statx

Submit a statx request and wait for completion.
"""
function statx!(ring::Ring, dfd::Integer, path::AbstractString, statx::Ref{Statx}; flags::Integer=0, mask::Integer=0)
    sqe_entry = sqe(ring)
    sqe_entry === nothing && throw(ArgumentError("no SQE available"))
    pathbuf = prep_statx!(sqe_entry, dfd, path, statx; flags=flags, mask=mask)
    GC.@preserve pathbuf statx begin
        submit_and_wait!(ring, 1)
        cqe = wait_cqe!(ring)
        result(cqe)
        seen!(ring, cqe)
        return statx[]
    end
end
