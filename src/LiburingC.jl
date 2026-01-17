module LiburingC

using Liburing_jll
export Liburing_jll

using CEnum: CEnum, @cenum

# Prologue file

# Intentionally minimal; add overrides here if Clang emits mismatched types.
const __extension__ = nothing
const __STDC_VERSION__ = 199901
const __has_attribute = 0
const __has_builtin = 0
const __has_feature = 0
const __has_extension = 0
const __has_include = 0
const __has_include_next = 0

# ioctl helper for BLOCK_URING_CMD_DISCARD
const _IOC_NRBITS = 8
const _IOC_TYPEBITS = 8
const _IOC_SIZEBITS = 14
const _IOC_DIRBITS = 2
const _IOC_NRSHIFT = 0
const _IOC_TYPESHIFT = _IOC_NRSHIFT + _IOC_NRBITS
const _IOC_SIZESHIFT = _IOC_TYPESHIFT + _IOC_TYPEBITS
const _IOC_DIRSHIFT = _IOC_SIZESHIFT + _IOC_SIZEBITS
const _IOC_NONE = 0

@inline function _IOC(dir, type, nr, size)
    return (Culong(dir) << _IOC_DIRSHIFT) |
           (Culong(type) << _IOC_TYPESHIFT) |
           (Culong(nr) << _IOC_NRSHIFT) |
           (Culong(size) << _IOC_SIZESHIFT)
end

@inline _IO(type, nr) = _IOC(_IOC_NONE, type, nr, 0)

# End of prologue file


const __uid_t = Cuint

const __mode_t = Cuint

const __off_t = Clong

const __pid_t = Cint

const __clock_t = Clong

const __id_t = Cuint

const __socklen_t = Cuint

const mode_t = __mode_t

const off_t = __off_t

const id_t = __id_t

struct __sigset_t
    __val::NTuple{16, Culong}
end

const sigset_t = __sigset_t

const socklen_t = __socklen_t

struct sigval
    data::NTuple{8, UInt8}
end

function Base.getproperty(x::Ptr{sigval}, f::Symbol)
    f === :sival_int && return Ptr{Cint}(x + 0)
    f === :sival_ptr && return Ptr{Ptr{Cvoid}}(x + 0)
    return getfield(x, f)
end

function Base.getproperty(x::sigval, f::Symbol)
    r = Ref{sigval}(x)
    ptr = Base.unsafe_convert(Ptr{sigval}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{sigval}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::sigval, private::Bool = false)
    (:sival_int, :sival_ptr, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

const sigval_t = sigval

struct __JL_Ctag_18
    data::NTuple{112, UInt8}
end

function Base.getproperty(x::Ptr{__JL_Ctag_18}, f::Symbol)
    f === :_pad && return Ptr{NTuple{28, Cint}}(x + 0)
    f === :_kill && return Ptr{__JL_Ctag_19}(x + 0)
    f === :_timer && return Ptr{__JL_Ctag_20}(x + 0)
    f === :_rt && return Ptr{__JL_Ctag_21}(x + 0)
    f === :_sigchld && return Ptr{__JL_Ctag_22}(x + 0)
    f === :_sigfault && return Ptr{__JL_Ctag_23}(x + 0)
    f === :_sigpoll && return Ptr{__JL_Ctag_24}(x + 0)
    return getfield(x, f)
end

function Base.getproperty(x::__JL_Ctag_18, f::Symbol)
    r = Ref{__JL_Ctag_18}(x)
    ptr = Base.unsafe_convert(Ptr{__JL_Ctag_18}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{__JL_Ctag_18}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::__JL_Ctag_18, private::Bool = false)
    (:_pad, :_kill, :_timer, :_rt, :_sigchld, :_sigfault, :_sigpoll, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

struct siginfo
    data::NTuple{128, UInt8}
end

function Base.getproperty(x::Ptr{siginfo}, f::Symbol)
    f === :si_signo && return Ptr{Cint}(x + 0)
    f === :si_errno && return Ptr{Cint}(x + 4)
    f === :si_code && return Ptr{Cint}(x + 8)
    f === :_sifields && return Ptr{__JL_Ctag_18}(x + 16)
    return getfield(x, f)
end

function Base.getproperty(x::siginfo, f::Symbol)
    r = Ref{siginfo}(x)
    ptr = Base.unsafe_convert(Ptr{siginfo}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{siginfo}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::siginfo, private::Bool = false)
    (:si_signo, :si_errno, :si_code, :_sifields, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

const siginfo_t = siginfo

const __u8 = Cuchar

const __u16 = Cushort

const __s32 = Cint

const __u32 = Cuint

const __u64 = Culonglong

@cenum idtype_t::UInt32 begin
    P_ALL = 0
    P_PID = 1
    P_PGID = 2
end

const __kernel_rwf_t = Cint

struct io_uring_sqe
    data::NTuple{64, UInt8}
end

function Base.getproperty(x::Ptr{io_uring_sqe}, f::Symbol)
    f === :opcode && return Ptr{__u8}(x + 0)
    f === :flags && return Ptr{__u8}(x + 1)
    f === :ioprio && return Ptr{__u16}(x + 2)
    f === :fd && return Ptr{__s32}(x + 4)
    f === :off && return Ptr{__u64}(x + 8)
    f === :addr2 && return Ptr{__u64}(x + 8)
    f === :cmd_op && return Ptr{__u32}(x + 8)
    f === :__pad1 && return Ptr{__u32}(x + 12)
    f === :addr && return Ptr{__u64}(x + 16)
    f === :splice_off_in && return Ptr{__u64}(x + 16)
    f === :level && return Ptr{__u32}(x + 16)
    f === :optname && return Ptr{__u32}(x + 20)
    f === :len && return Ptr{__u32}(x + 24)
    f === :rw_flags && return Ptr{__kernel_rwf_t}(x + 28)
    f === :fsync_flags && return Ptr{__u32}(x + 28)
    f === :poll_events && return Ptr{__u16}(x + 28)
    f === :poll32_events && return Ptr{__u32}(x + 28)
    f === :sync_range_flags && return Ptr{__u32}(x + 28)
    f === :msg_flags && return Ptr{__u32}(x + 28)
    f === :timeout_flags && return Ptr{__u32}(x + 28)
    f === :accept_flags && return Ptr{__u32}(x + 28)
    f === :cancel_flags && return Ptr{__u32}(x + 28)
    f === :open_flags && return Ptr{__u32}(x + 28)
    f === :statx_flags && return Ptr{__u32}(x + 28)
    f === :fadvise_advice && return Ptr{__u32}(x + 28)
    f === :splice_flags && return Ptr{__u32}(x + 28)
    f === :rename_flags && return Ptr{__u32}(x + 28)
    f === :unlink_flags && return Ptr{__u32}(x + 28)
    f === :hardlink_flags && return Ptr{__u32}(x + 28)
    f === :xattr_flags && return Ptr{__u32}(x + 28)
    f === :msg_ring_flags && return Ptr{__u32}(x + 28)
    f === :uring_cmd_flags && return Ptr{__u32}(x + 28)
    f === :waitid_flags && return Ptr{__u32}(x + 28)
    f === :futex_flags && return Ptr{__u32}(x + 28)
    f === :install_fd_flags && return Ptr{__u32}(x + 28)
    f === :nop_flags && return Ptr{__u32}(x + 28)
    f === :pipe_flags && return Ptr{__u32}(x + 28)
    f === :user_data && return Ptr{__u64}(x + 32)
    f === :buf_index && return Ptr{__u16}(x + 40)
    f === :buf_group && return Ptr{__u16}(x + 40)
    f === :personality && return Ptr{__u16}(x + 42)
    f === :splice_fd_in && return Ptr{__s32}(x + 44)
    f === :file_index && return Ptr{__u32}(x + 44)
    f === :zcrx_ifq_idx && return Ptr{__u32}(x + 44)
    f === :optlen && return Ptr{__u32}(x + 44)
    f === :addr_len && return Ptr{__u16}(x + 44)
    f === :__pad3 && return Ptr{NTuple{1, __u16}}(x + 46)
    f === :addr3 && return Ptr{__u64}(x + 48)
    f === :__pad2 && return Ptr{NTuple{1, __u64}}(x + 56)
    f === :optval && return Ptr{__u64}(x + 48)
    f === :cmd && return Ptr{NTuple{0, __u8}}(x + 48)
    return getfield(x, f)
end

function Base.getproperty(x::io_uring_sqe, f::Symbol)
    r = Ref{io_uring_sqe}(x)
    ptr = Base.unsafe_convert(Ptr{io_uring_sqe}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{io_uring_sqe}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::io_uring_sqe, private::Bool = false)
    (:opcode, :flags, :ioprio, :fd, :off, :addr2, :cmd_op, :__pad1, :addr, :splice_off_in, :level, :optname, :len, :rw_flags, :fsync_flags, :poll_events, :poll32_events, :sync_range_flags, :msg_flags, :timeout_flags, :accept_flags, :cancel_flags, :open_flags, :statx_flags, :fadvise_advice, :splice_flags, :rename_flags, :unlink_flags, :hardlink_flags, :xattr_flags, :msg_ring_flags, :uring_cmd_flags, :waitid_flags, :futex_flags, :install_fd_flags, :nop_flags, :pipe_flags, :user_data, :buf_index, :buf_group, :personality, :splice_fd_in, :file_index, :zcrx_ifq_idx, :optlen, :addr_len, :__pad3, :addr3, :__pad2, :optval, :cmd, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

struct io_uring_sq
    khead::Ptr{Cuint}
    ktail::Ptr{Cuint}
    kring_mask::Ptr{Cuint}
    kring_entries::Ptr{Cuint}
    kflags::Ptr{Cuint}
    kdropped::Ptr{Cuint}
    array::Ptr{Cuint}
    sqes::Ptr{io_uring_sqe}
    sqe_head::Cuint
    sqe_tail::Cuint
    ring_sz::Csize_t
    ring_ptr::Ptr{Cvoid}
    ring_mask::Cuint
    ring_entries::Cuint
    pad::NTuple{2, Cuint}
end

struct io_uring_cqe
    user_data::__u64
    res::__s32
    flags::__u32
    big_cqe::Ptr{__u64}
end

struct io_uring_cq
    khead::Ptr{Cuint}
    ktail::Ptr{Cuint}
    kring_mask::Ptr{Cuint}
    kring_entries::Ptr{Cuint}
    kflags::Ptr{Cuint}
    koverflow::Ptr{Cuint}
    cqes::Ptr{io_uring_cqe}
    ring_sz::Csize_t
    ring_ptr::Ptr{Cvoid}
    ring_mask::Cuint
    ring_entries::Cuint
    pad::NTuple{2, Cuint}
end

struct io_uring
    sq::io_uring_sq
    cq::io_uring_cq
    flags::Cuint
    ring_fd::Cint
    features::Cuint
    enter_ring_fd::Cint
    int_flags::__u8
    pad::NTuple{3, __u8}
    pad2::Cuint
end

struct io_uring_cqe_iter
    cqes::Ptr{io_uring_cqe}
    mask::Cuint
    shift::Cuint
    head::Cuint
    tail::Cuint
end

"""
    io_uring_cqe_iter_init(ring)

### Prototype
```c
static inline struct io_uring_cqe_iter io_uring_cqe_iter_init(const struct io_uring *ring);
```
"""
function io_uring_cqe_iter_init(ring)
    @ccall liburing.io_uring_cqe_iter_init(ring::Ptr{io_uring})::io_uring_cqe_iter
end

"""
    io_uring_cqe_iter_next(iter, cqe)

### Prototype
```c
static inline bool io_uring_cqe_iter_next(struct io_uring_cqe_iter *iter, struct io_uring_cqe **cqe);
```
"""
function io_uring_cqe_iter_next(iter, cqe)
    @ccall liburing.io_uring_cqe_iter_next(iter::Ptr{io_uring_cqe_iter}, cqe::Ptr{Ptr{io_uring_cqe}})::Bool
end

struct __kernel_timespec
    tv_sec::Int64
    tv_nsec::Clonglong
end

struct open_how
    flags::UInt64
    mode::UInt64
    resolve::UInt64
end

struct futex_waitv
    val::UInt64
    uaddr::UInt64
    flags::UInt32
    __reserved::UInt32
end

@cenum io_uring_sqe_flags_bit::UInt32 begin
    IOSQE_FIXED_FILE_BIT = 0
    IOSQE_IO_DRAIN_BIT = 1
    IOSQE_IO_LINK_BIT = 2
    IOSQE_IO_HARDLINK_BIT = 3
    IOSQE_ASYNC_BIT = 4
    IOSQE_BUFFER_SELECT_BIT = 5
    IOSQE_CQE_SKIP_SUCCESS_BIT = 6
end

@cenum io_uring_op::UInt32 begin
    IORING_OP_NOP = 0
    IORING_OP_READV = 1
    IORING_OP_WRITEV = 2
    IORING_OP_FSYNC = 3
    IORING_OP_READ_FIXED = 4
    IORING_OP_WRITE_FIXED = 5
    IORING_OP_POLL_ADD = 6
    IORING_OP_POLL_REMOVE = 7
    IORING_OP_SYNC_FILE_RANGE = 8
    IORING_OP_SENDMSG = 9
    IORING_OP_RECVMSG = 10
    IORING_OP_TIMEOUT = 11
    IORING_OP_TIMEOUT_REMOVE = 12
    IORING_OP_ACCEPT = 13
    IORING_OP_ASYNC_CANCEL = 14
    IORING_OP_LINK_TIMEOUT = 15
    IORING_OP_CONNECT = 16
    IORING_OP_FALLOCATE = 17
    IORING_OP_OPENAT = 18
    IORING_OP_CLOSE = 19
    IORING_OP_FILES_UPDATE = 20
    IORING_OP_STATX = 21
    IORING_OP_READ = 22
    IORING_OP_WRITE = 23
    IORING_OP_FADVISE = 24
    IORING_OP_MADVISE = 25
    IORING_OP_SEND = 26
    IORING_OP_RECV = 27
    IORING_OP_OPENAT2 = 28
    IORING_OP_EPOLL_CTL = 29
    IORING_OP_SPLICE = 30
    IORING_OP_PROVIDE_BUFFERS = 31
    IORING_OP_REMOVE_BUFFERS = 32
    IORING_OP_TEE = 33
    IORING_OP_SHUTDOWN = 34
    IORING_OP_RENAMEAT = 35
    IORING_OP_UNLINKAT = 36
    IORING_OP_MKDIRAT = 37
    IORING_OP_SYMLINKAT = 38
    IORING_OP_LINKAT = 39
    IORING_OP_MSG_RING = 40
    IORING_OP_FSETXATTR = 41
    IORING_OP_SETXATTR = 42
    IORING_OP_FGETXATTR = 43
    IORING_OP_GETXATTR = 44
    IORING_OP_SOCKET = 45
    IORING_OP_URING_CMD = 46
    IORING_OP_SEND_ZC = 47
    IORING_OP_SENDMSG_ZC = 48
    IORING_OP_READ_MULTISHOT = 49
    IORING_OP_WAITID = 50
    IORING_OP_FUTEX_WAIT = 51
    IORING_OP_FUTEX_WAKE = 52
    IORING_OP_FUTEX_WAITV = 53
    IORING_OP_FIXED_FD_INSTALL = 54
    IORING_OP_FTRUNCATE = 55
    IORING_OP_BIND = 56
    IORING_OP_LISTEN = 57
    IORING_OP_RECV_ZC = 58
    IORING_OP_EPOLL_WAIT = 59
    IORING_OP_READV_FIXED = 60
    IORING_OP_WRITEV_FIXED = 61
    IORING_OP_PIPE = 62
    IORING_OP_LAST = 63
end

@cenum io_uring_msg_ring_flags::UInt32 begin
    IORING_MSG_DATA = 0
    IORING_MSG_SEND_FD = 1
end

struct io_sqring_offsets
    head::__u32
    tail::__u32
    ring_mask::__u32
    ring_entries::__u32
    flags::__u32
    dropped::__u32
    array::__u32
    resv1::__u32
    user_addr::__u64
end

struct io_cqring_offsets
    head::__u32
    tail::__u32
    ring_mask::__u32
    ring_entries::__u32
    overflow::__u32
    cqes::__u32
    flags::__u32
    resv1::__u32
    user_addr::__u64
end

struct io_uring_params
    sq_entries::__u32
    cq_entries::__u32
    flags::__u32
    sq_thread_cpu::__u32
    sq_thread_idle::__u32
    features::__u32
    wq_fd::__u32
    resv::NTuple{3, __u32}
    sq_off::io_sqring_offsets
    cq_off::io_cqring_offsets
end

@cenum io_uring_register_op::UInt32 begin
    IORING_REGISTER_BUFFERS = 0
    IORING_UNREGISTER_BUFFERS = 1
    IORING_REGISTER_FILES = 2
    IORING_UNREGISTER_FILES = 3
    IORING_REGISTER_EVENTFD = 4
    IORING_UNREGISTER_EVENTFD = 5
    IORING_REGISTER_FILES_UPDATE = 6
    IORING_REGISTER_EVENTFD_ASYNC = 7
    IORING_REGISTER_PROBE = 8
    IORING_REGISTER_PERSONALITY = 9
    IORING_UNREGISTER_PERSONALITY = 10
    IORING_REGISTER_RESTRICTIONS = 11
    IORING_REGISTER_ENABLE_RINGS = 12
    IORING_REGISTER_FILES2 = 13
    IORING_REGISTER_FILES_UPDATE2 = 14
    IORING_REGISTER_BUFFERS2 = 15
    IORING_REGISTER_BUFFERS_UPDATE = 16
    IORING_REGISTER_IOWQ_AFF = 17
    IORING_UNREGISTER_IOWQ_AFF = 18
    IORING_REGISTER_IOWQ_MAX_WORKERS = 19
    IORING_REGISTER_RING_FDS = 20
    IORING_UNREGISTER_RING_FDS = 21
    IORING_REGISTER_PBUF_RING = 22
    IORING_UNREGISTER_PBUF_RING = 23
    IORING_REGISTER_SYNC_CANCEL = 24
    IORING_REGISTER_FILE_ALLOC_RANGE = 25
    IORING_REGISTER_PBUF_STATUS = 26
    IORING_REGISTER_NAPI = 27
    IORING_UNREGISTER_NAPI = 28
    IORING_REGISTER_CLOCK = 29
    IORING_REGISTER_CLONE_BUFFERS = 30
    IORING_REGISTER_SEND_MSG_RING = 31
    IORING_REGISTER_ZCRX_IFQ = 32
    IORING_REGISTER_RESIZE_RINGS = 33
    IORING_REGISTER_MEM_REGION = 34
    IORING_REGISTER_LAST = 35
    IORING_REGISTER_USE_REGISTERED_RING = 0x0000000080000000
end

@cenum io_wq_type::UInt32 begin
    IO_WQ_BOUND = 0
    IO_WQ_UNBOUND = 1
end

struct io_uring_files_update
    data::NTuple{16, UInt8}
end

function Base.getproperty(x::Ptr{io_uring_files_update}, f::Symbol)
    f === :offset && return Ptr{__u32}(x + 0)
    f === :resv && return Ptr{__u32}(x + 4)
    f === :fds && return Ptr{__u64}(x + 8)
    return getfield(x, f)
end

function Base.getproperty(x::io_uring_files_update, f::Symbol)
    r = Ref{io_uring_files_update}(x)
    ptr = Base.unsafe_convert(Ptr{io_uring_files_update}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{io_uring_files_update}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::io_uring_files_update, private::Bool = false)
    (:offset, :resv, :fds, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

@cenum __JL_Ctag_14::UInt32 begin
    IORING_MEM_REGION_TYPE_USER = 1
end

struct io_uring_region_desc
    user_addr::__u64
    size::__u64
    flags::__u32
    id::__u32
    mmap_offset::__u64
    __resv::NTuple{4, __u64}
end

@cenum __JL_Ctag_15::UInt32 begin
    IORING_MEM_REGION_REG_WAIT_ARG = 1
end

struct io_uring_mem_region_reg
    region_uptr::__u64
    flags::__u64
    __resv::NTuple{2, __u64}
end

struct io_uring_rsrc_register
    data::NTuple{32, UInt8}
end

function Base.getproperty(x::Ptr{io_uring_rsrc_register}, f::Symbol)
    f === :nr && return Ptr{__u32}(x + 0)
    f === :flags && return Ptr{__u32}(x + 4)
    f === :resv2 && return Ptr{__u64}(x + 8)
    f === :data && return Ptr{__u64}(x + 16)
    f === :tags && return Ptr{__u64}(x + 24)
    return getfield(x, f)
end

function Base.getproperty(x::io_uring_rsrc_register, f::Symbol)
    r = Ref{io_uring_rsrc_register}(x)
    ptr = Base.unsafe_convert(Ptr{io_uring_rsrc_register}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{io_uring_rsrc_register}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::io_uring_rsrc_register, private::Bool = false)
    (:nr, :flags, :resv2, :data, :tags, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

struct io_uring_rsrc_update
    data::NTuple{16, UInt8}
end

function Base.getproperty(x::Ptr{io_uring_rsrc_update}, f::Symbol)
    f === :offset && return Ptr{__u32}(x + 0)
    f === :resv && return Ptr{__u32}(x + 4)
    f === :data && return Ptr{__u64}(x + 8)
    return getfield(x, f)
end

function Base.getproperty(x::io_uring_rsrc_update, f::Symbol)
    r = Ref{io_uring_rsrc_update}(x)
    ptr = Base.unsafe_convert(Ptr{io_uring_rsrc_update}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{io_uring_rsrc_update}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::io_uring_rsrc_update, private::Bool = false)
    (:offset, :resv, :data, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

struct io_uring_rsrc_update2
    data::NTuple{32, UInt8}
end

function Base.getproperty(x::Ptr{io_uring_rsrc_update2}, f::Symbol)
    f === :offset && return Ptr{__u32}(x + 0)
    f === :resv && return Ptr{__u32}(x + 4)
    f === :data && return Ptr{__u64}(x + 8)
    f === :tags && return Ptr{__u64}(x + 16)
    f === :nr && return Ptr{__u32}(x + 24)
    f === :resv2 && return Ptr{__u32}(x + 28)
    return getfield(x, f)
end

function Base.getproperty(x::io_uring_rsrc_update2, f::Symbol)
    r = Ref{io_uring_rsrc_update2}(x)
    ptr = Base.unsafe_convert(Ptr{io_uring_rsrc_update2}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{io_uring_rsrc_update2}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::io_uring_rsrc_update2, private::Bool = false)
    (:offset, :resv, :data, :tags, :nr, :resv2, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

struct io_uring_probe_op
    op::__u8
    resv::__u8
    flags::__u16
    resv2::__u32
end

struct io_uring_probe
    last_op::__u8
    ops_len::__u8
    resv::__u16
    resv2::NTuple{3, __u32}
    ops::Ptr{io_uring_probe_op}
end

struct io_uring_restriction
    data::NTuple{16, UInt8}
end

function Base.getproperty(x::Ptr{io_uring_restriction}, f::Symbol)
    f === :opcode && return Ptr{__u16}(x + 0)
    f === :register_op && return Ptr{__u8}(x + 2)
    f === :sqe_op && return Ptr{__u8}(x + 2)
    f === :sqe_flags && return Ptr{__u8}(x + 2)
    f === :resv && return Ptr{__u8}(x + 3)
    f === :resv2 && return Ptr{NTuple{3, __u32}}(x + 4)
    return getfield(x, f)
end

function Base.getproperty(x::io_uring_restriction, f::Symbol)
    r = Ref{io_uring_restriction}(x)
    ptr = Base.unsafe_convert(Ptr{io_uring_restriction}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{io_uring_restriction}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::io_uring_restriction, private::Bool = false)
    (:opcode, :register_op, :sqe_op, :sqe_flags, :resv, :resv2, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

struct io_uring_clock_register
    clockid::__u32
    __resv::NTuple{3, __u32}
end

@cenum __JL_Ctag_16::UInt32 begin
    IORING_REGISTER_SRC_REGISTERED = 1
    IORING_REGISTER_DST_REPLACE = 2
end

struct io_uring_clone_buffers
    src_fd::__u32
    flags::__u32
    src_off::__u32
    dst_off::__u32
    nr::__u32
    pad::NTuple{3, __u32}
end

struct io_uring_buf
    addr::__u64
    len::__u32
    bid::__u16
    resv::__u16
end

struct io_uring_buf_ring
    data::NTuple{16, UInt8}
end

function Base.getproperty(x::Ptr{io_uring_buf_ring}, f::Symbol)
    f === :resv1 && return Ptr{__u64}(x + 0)
    f === :resv2 && return Ptr{__u32}(x + 8)
    f === :resv3 && return Ptr{__u16}(x + 12)
    f === :tail && return Ptr{__u16}(x + 14)
    f === :bufs && return Ptr{NTuple{0, io_uring_buf}}(x + 0)
    return getfield(x, f)
end

function Base.getproperty(x::io_uring_buf_ring, f::Symbol)
    r = Ref{io_uring_buf_ring}(x)
    ptr = Base.unsafe_convert(Ptr{io_uring_buf_ring}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{io_uring_buf_ring}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::io_uring_buf_ring, private::Bool = false)
    (:resv1, :resv2, :resv3, :tail, :bufs, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

@cenum io_uring_register_pbuf_ring_flags::UInt32 begin
    IOU_PBUF_RING_MMAP = 1
    IOU_PBUF_RING_INC = 2
end

struct io_uring_buf_reg
    ring_addr::__u64
    ring_entries::__u32
    bgid::__u16
    flags::__u16
    resv::NTuple{3, __u64}
end

struct io_uring_buf_status
    buf_group::__u32
    head::__u32
    resv::NTuple{8, __u32}
end

struct io_uring_napi
    busy_poll_to::__u32
    prefer_busy_poll::__u8
    pad::NTuple{3, __u8}
    resv::__u64
end

@cenum io_uring_register_restriction_op::UInt32 begin
    IORING_RESTRICTION_REGISTER_OP = 0
    IORING_RESTRICTION_SQE_OP = 1
    IORING_RESTRICTION_SQE_FLAGS_ALLOWED = 2
    IORING_RESTRICTION_SQE_FLAGS_REQUIRED = 3
    IORING_RESTRICTION_LAST = 4
end

@cenum __JL_Ctag_17::UInt32 begin
    IORING_REG_WAIT_TS = 1
end

struct io_uring_reg_wait
    ts::__kernel_timespec
    min_wait_usec::__u32
    flags::__u32
    sigmask::__u64
    sigmask_sz::__u32
    pad::NTuple{3, __u32}
    pad2::NTuple{2, __u64}
end

struct io_uring_getevents_arg
    sigmask::__u64
    sigmask_sz::__u32
    min_wait_usec::__u32
    ts::__u64
end

struct io_uring_sync_cancel_reg
    addr::__u64
    fd::__s32
    flags::__u32
    timeout::__kernel_timespec
    opcode::__u8
    pad::NTuple{7, __u8}
    pad2::NTuple{3, __u64}
end

struct io_uring_file_index_range
    off::__u32
    len::__u32
    resv::__u64
end

struct io_uring_recvmsg_out
    namelen::__u32
    controllen::__u32
    payloadlen::__u32
    flags::__u32
end

@cenum io_uring_socket_op::UInt32 begin
    SOCKET_URING_OP_SIOCINQ = 0
    SOCKET_URING_OP_SIOCOUTQ = 1
    SOCKET_URING_OP_GETSOCKOPT = 2
    SOCKET_URING_OP_SETSOCKOPT = 3
    SOCKET_URING_OP_TX_TIMESTAMP = 4
end

struct io_timespec
    tv_sec::__u64
    tv_nsec::__u64
end

struct io_uring_zcrx_rqe
    off::__u64
    len::__u32
    __pad::__u32
end

struct io_uring_zcrx_cqe
    off::__u64
    __pad::__u64
end

struct io_uring_zcrx_offsets
    head::__u32
    tail::__u32
    rqes::__u32
    __resv2::__u32
    __resv::NTuple{2, __u64}
end

@cenum io_uring_zcrx_area_flags::UInt32 begin
    IORING_ZCRX_AREA_DMABUF = 1
end

struct io_uring_zcrx_area_reg
    addr::__u64
    len::__u64
    rq_area_token::__u64
    flags::__u32
    dmabuf_fd::__u32
    __resv2::NTuple{2, __u64}
end

struct io_uring_zcrx_ifq_reg
    if_idx::__u32
    if_rxq::__u32
    rq_entries::__u32
    flags::__u32
    area_ptr::__u64
    region_ptr::__u64
    offsets::io_uring_zcrx_offsets
    zcrx_id::__u32
    __resv2::__u32
    __resv::NTuple{3, __u64}
end

struct io_uring_zcrx_rq
    khead::Ptr{__u32}
    ktail::Ptr{__u32}
    rq_tail::__u32
    ring_entries::Cuint
    rqes::Ptr{io_uring_zcrx_rqe}
    ring_ptr::Ptr{Cvoid}
end

"""
    uring_ptr_to_u64(ptr)

### Prototype
```c
static inline __u64 uring_ptr_to_u64(const void *ptr);
```
"""
function uring_ptr_to_u64(ptr)
    @ccall liburing.uring_ptr_to_u64(ptr::Ptr{Cvoid})::__u64
end

"""
    io_uring_get_probe_ring(ring)

### Prototype
```c
struct io_uring_probe *io_uring_get_probe_ring(struct io_uring *ring);
```
"""
function io_uring_get_probe_ring(ring)
    @ccall liburing.io_uring_get_probe_ring(ring::Ptr{io_uring})::Ptr{io_uring_probe}
end

"""
    io_uring_get_probe()

### Prototype
```c
struct io_uring_probe *io_uring_get_probe(void);
```
"""
function io_uring_get_probe()
    @ccall liburing.io_uring_get_probe()::Ptr{io_uring_probe}
end

"""
    io_uring_free_probe(probe)

### Prototype
```c
void io_uring_free_probe(struct io_uring_probe *probe);
```
"""
function io_uring_free_probe(probe)
    @ccall liburing.io_uring_free_probe(probe::Ptr{io_uring_probe})::Cvoid
end

"""
    io_uring_opcode_supported(p, op)

### Prototype
```c
IOURINGINLINE int io_uring_opcode_supported(const struct io_uring_probe *p, int op);
```
"""
function io_uring_opcode_supported(p, op)
    @ccall liburing.io_uring_opcode_supported(p::Ptr{io_uring_probe}, op::Cint)::Cint
end

"""
    io_uring_queue_init_mem(entries, ring, p, buf, buf_size)

### Prototype
```c
int io_uring_queue_init_mem(unsigned entries, struct io_uring *ring, struct io_uring_params *p, void *buf, size_t buf_size);
```
"""
function io_uring_queue_init_mem(entries, ring, p, buf, buf_size)
    @ccall liburing.io_uring_queue_init_mem(entries::Cuint, ring::Ptr{io_uring}, p::Ptr{io_uring_params}, buf::Ptr{Cvoid}, buf_size::Csize_t)::Cint
end

"""
    io_uring_queue_init_params(entries, ring, p)

### Prototype
```c
int io_uring_queue_init_params(unsigned entries, struct io_uring *ring, struct io_uring_params *p);
```
"""
function io_uring_queue_init_params(entries, ring, p)
    @ccall liburing.io_uring_queue_init_params(entries::Cuint, ring::Ptr{io_uring}, p::Ptr{io_uring_params})::Cint
end

"""
    io_uring_queue_init(entries, ring, flags)

### Prototype
```c
int io_uring_queue_init(unsigned entries, struct io_uring *ring, unsigned flags);
```
"""
function io_uring_queue_init(entries, ring, flags)
    @ccall liburing.io_uring_queue_init(entries::Cuint, ring::Ptr{io_uring}, flags::Cuint)::Cint
end

"""
    io_uring_queue_mmap(fd, p, ring)

### Prototype
```c
int io_uring_queue_mmap(int fd, struct io_uring_params *p, struct io_uring *ring);
```
"""
function io_uring_queue_mmap(fd, p, ring)
    @ccall liburing.io_uring_queue_mmap(fd::Cint, p::Ptr{io_uring_params}, ring::Ptr{io_uring})::Cint
end

"""
    io_uring_ring_dontfork(ring)

### Prototype
```c
int io_uring_ring_dontfork(struct io_uring *ring);
```
"""
function io_uring_ring_dontfork(ring)
    @ccall liburing.io_uring_ring_dontfork(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_queue_exit(ring)

### Prototype
```c
void io_uring_queue_exit(struct io_uring *ring);
```
"""
function io_uring_queue_exit(ring)
    @ccall liburing.io_uring_queue_exit(ring::Ptr{io_uring})::Cvoid
end

"""
    io_uring_peek_batch_cqe(ring, cqes, count)

### Prototype
```c
unsigned io_uring_peek_batch_cqe(struct io_uring *ring, struct io_uring_cqe **cqes, unsigned count);
```
"""
function io_uring_peek_batch_cqe(ring, cqes, count)
    @ccall liburing.io_uring_peek_batch_cqe(ring::Ptr{io_uring}, cqes::Ptr{Ptr{io_uring_cqe}}, count::Cuint)::Cuint
end

"""
    io_uring_wait_cqes(ring, cqe_ptr, wait_nr, ts, sigmask)

### Prototype
```c
int io_uring_wait_cqes(struct io_uring *ring, struct io_uring_cqe **cqe_ptr, unsigned wait_nr, struct __kernel_timespec *ts, sigset_t *sigmask);
```
"""
function io_uring_wait_cqes(ring, cqe_ptr, wait_nr, ts, sigmask)
    @ccall liburing.io_uring_wait_cqes(ring::Ptr{io_uring}, cqe_ptr::Ptr{Ptr{io_uring_cqe}}, wait_nr::Cuint, ts::Ptr{__kernel_timespec}, sigmask::Ptr{sigset_t})::Cint
end

"""
    io_uring_wait_cqes_min_timeout(ring, cqe_ptr, wait_nr, ts, min_ts_usec, sigmask)

### Prototype
```c
int io_uring_wait_cqes_min_timeout(struct io_uring *ring, struct io_uring_cqe **cqe_ptr, unsigned wait_nr, struct __kernel_timespec *ts, unsigned int min_ts_usec, sigset_t *sigmask);
```
"""
function io_uring_wait_cqes_min_timeout(ring, cqe_ptr, wait_nr, ts, min_ts_usec, sigmask)
    @ccall liburing.io_uring_wait_cqes_min_timeout(ring::Ptr{io_uring}, cqe_ptr::Ptr{Ptr{io_uring_cqe}}, wait_nr::Cuint, ts::Ptr{__kernel_timespec}, min_ts_usec::Cuint, sigmask::Ptr{sigset_t})::Cint
end

"""
    io_uring_wait_cqe_timeout(ring, cqe_ptr, ts)

### Prototype
```c
int io_uring_wait_cqe_timeout(struct io_uring *ring, struct io_uring_cqe **cqe_ptr, struct __kernel_timespec *ts);
```
"""
function io_uring_wait_cqe_timeout(ring, cqe_ptr, ts)
    @ccall liburing.io_uring_wait_cqe_timeout(ring::Ptr{io_uring}, cqe_ptr::Ptr{Ptr{io_uring_cqe}}, ts::Ptr{__kernel_timespec})::Cint
end

"""
    io_uring_submit(ring)

### Prototype
```c
int io_uring_submit(struct io_uring *ring);
```
"""
function io_uring_submit(ring)
    @ccall liburing.io_uring_submit(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_submit_and_wait(ring, wait_nr)

### Prototype
```c
int io_uring_submit_and_wait(struct io_uring *ring, unsigned wait_nr);
```
"""
function io_uring_submit_and_wait(ring, wait_nr)
    @ccall liburing.io_uring_submit_and_wait(ring::Ptr{io_uring}, wait_nr::Cuint)::Cint
end

"""
    io_uring_submit_and_wait_timeout(ring, cqe_ptr, wait_nr, ts, sigmask)

### Prototype
```c
int io_uring_submit_and_wait_timeout(struct io_uring *ring, struct io_uring_cqe **cqe_ptr, unsigned wait_nr, struct __kernel_timespec *ts, sigset_t *sigmask);
```
"""
function io_uring_submit_and_wait_timeout(ring, cqe_ptr, wait_nr, ts, sigmask)
    @ccall liburing.io_uring_submit_and_wait_timeout(ring::Ptr{io_uring}, cqe_ptr::Ptr{Ptr{io_uring_cqe}}, wait_nr::Cuint, ts::Ptr{__kernel_timespec}, sigmask::Ptr{sigset_t})::Cint
end

"""
    io_uring_submit_and_wait_min_timeout(ring, cqe_ptr, wait_nr, ts, min_wait, sigmask)

### Prototype
```c
int io_uring_submit_and_wait_min_timeout(struct io_uring *ring, struct io_uring_cqe **cqe_ptr, unsigned wait_nr, struct __kernel_timespec *ts, unsigned min_wait, sigset_t *sigmask);
```
"""
function io_uring_submit_and_wait_min_timeout(ring, cqe_ptr, wait_nr, ts, min_wait, sigmask)
    @ccall liburing.io_uring_submit_and_wait_min_timeout(ring::Ptr{io_uring}, cqe_ptr::Ptr{Ptr{io_uring_cqe}}, wait_nr::Cuint, ts::Ptr{__kernel_timespec}, min_wait::Cuint, sigmask::Ptr{sigset_t})::Cint
end

"""
    io_uring_submit_and_wait_reg(ring, cqe_ptr, wait_nr, reg_index)

### Prototype
```c
int io_uring_submit_and_wait_reg(struct io_uring *ring, struct io_uring_cqe **cqe_ptr, unsigned wait_nr, int reg_index);
```
"""
function io_uring_submit_and_wait_reg(ring, cqe_ptr, wait_nr, reg_index)
    @ccall liburing.io_uring_submit_and_wait_reg(ring::Ptr{io_uring}, cqe_ptr::Ptr{Ptr{io_uring_cqe}}, wait_nr::Cuint, reg_index::Cint)::Cint
end

"""
    io_uring_register_wait_reg(ring, reg, nr)

### Prototype
```c
int io_uring_register_wait_reg(struct io_uring *ring, struct io_uring_reg_wait *reg, int nr);
```
"""
function io_uring_register_wait_reg(ring, reg, nr)
    @ccall liburing.io_uring_register_wait_reg(ring::Ptr{io_uring}, reg::Ptr{io_uring_reg_wait}, nr::Cint)::Cint
end

"""
    io_uring_resize_rings(ring, p)

### Prototype
```c
int io_uring_resize_rings(struct io_uring *ring, struct io_uring_params *p);
```
"""
function io_uring_resize_rings(ring, p)
    @ccall liburing.io_uring_resize_rings(ring::Ptr{io_uring}, p::Ptr{io_uring_params})::Cint
end

"""
    io_uring_clone_buffers_offset(dst, src, dst_off, src_off, nr, flags)

### Prototype
```c
int io_uring_clone_buffers_offset(struct io_uring *dst, struct io_uring *src, unsigned int dst_off, unsigned int src_off, unsigned int nr, unsigned int flags);
```
"""
function io_uring_clone_buffers_offset(dst, src, dst_off, src_off, nr, flags)
    @ccall liburing.io_uring_clone_buffers_offset(dst::Ptr{io_uring}, src::Ptr{io_uring}, dst_off::Cuint, src_off::Cuint, nr::Cuint, flags::Cuint)::Cint
end

"""
    __io_uring_clone_buffers_offset(dst, src, dst_off, src_off, nr, flags)

### Prototype
```c
int __io_uring_clone_buffers_offset(struct io_uring *dst, struct io_uring *src, unsigned int dst_off, unsigned int src_off, unsigned int nr, unsigned int flags);
```
"""
function __io_uring_clone_buffers_offset(dst, src, dst_off, src_off, nr, flags)
    @ccall liburing.__io_uring_clone_buffers_offset(dst::Ptr{io_uring}, src::Ptr{io_uring}, dst_off::Cuint, src_off::Cuint, nr::Cuint, flags::Cuint)::Cint
end

"""
    io_uring_clone_buffers_c(dst, src)

### Prototype
```c
int io_uring_clone_buffers(struct io_uring *dst, struct io_uring *src);
```
"""
function io_uring_clone_buffers_c(dst, src)
    @ccall liburing.io_uring_clone_buffers(dst::Ptr{io_uring}, src::Ptr{io_uring})::Cint
end

"""
    __io_uring_clone_buffers(dst, src, flags)

### Prototype
```c
int __io_uring_clone_buffers(struct io_uring *dst, struct io_uring *src, unsigned int flags);
```
"""
function __io_uring_clone_buffers(dst, src, flags)
    @ccall liburing.__io_uring_clone_buffers(dst::Ptr{io_uring}, src::Ptr{io_uring}, flags::Cuint)::Cint
end

"""
    io_uring_register_buffers(ring, iovecs, nr_iovecs)

### Prototype
```c
int io_uring_register_buffers(struct io_uring *ring, const struct iovec *iovecs, unsigned nr_iovecs);
```
"""
function io_uring_register_buffers(ring, iovecs, nr_iovecs)
    @ccall liburing.io_uring_register_buffers(ring::Ptr{io_uring}, iovecs::Ptr{Cvoid}, nr_iovecs::Cuint)::Cint
end

"""
    io_uring_register_buffers_tags(ring, iovecs, tags, nr)

### Prototype
```c
int io_uring_register_buffers_tags(struct io_uring *ring, const struct iovec *iovecs, const __u64 *tags, unsigned nr);
```
"""
function io_uring_register_buffers_tags(ring, iovecs, tags, nr)
    @ccall liburing.io_uring_register_buffers_tags(ring::Ptr{io_uring}, iovecs::Ptr{Cvoid}, tags::Ptr{__u64}, nr::Cuint)::Cint
end

"""
    io_uring_register_buffers_sparse(ring, nr)

### Prototype
```c
int io_uring_register_buffers_sparse(struct io_uring *ring, unsigned nr);
```
"""
function io_uring_register_buffers_sparse(ring, nr)
    @ccall liburing.io_uring_register_buffers_sparse(ring::Ptr{io_uring}, nr::Cuint)::Cint
end

"""
    io_uring_register_buffers_update_tag(ring, off, iovecs, tags, nr)

### Prototype
```c
int io_uring_register_buffers_update_tag(struct io_uring *ring, unsigned off, const struct iovec *iovecs, const __u64 *tags, unsigned nr);
```
"""
function io_uring_register_buffers_update_tag(ring, off, iovecs, tags, nr)
    @ccall liburing.io_uring_register_buffers_update_tag(ring::Ptr{io_uring}, off::Cuint, iovecs::Ptr{Cvoid}, tags::Ptr{__u64}, nr::Cuint)::Cint
end

"""
    io_uring_unregister_buffers(ring)

### Prototype
```c
int io_uring_unregister_buffers(struct io_uring *ring);
```
"""
function io_uring_unregister_buffers(ring)
    @ccall liburing.io_uring_unregister_buffers(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_register_files(ring, files, nr_files)

### Prototype
```c
int io_uring_register_files(struct io_uring *ring, const int *files, unsigned nr_files);
```
"""
function io_uring_register_files(ring, files, nr_files)
    @ccall liburing.io_uring_register_files(ring::Ptr{io_uring}, files::Ptr{Cint}, nr_files::Cuint)::Cint
end

"""
    io_uring_register_files_tags(ring, files, tags, nr)

### Prototype
```c
int io_uring_register_files_tags(struct io_uring *ring, const int *files, const __u64 *tags, unsigned nr);
```
"""
function io_uring_register_files_tags(ring, files, tags, nr)
    @ccall liburing.io_uring_register_files_tags(ring::Ptr{io_uring}, files::Ptr{Cint}, tags::Ptr{__u64}, nr::Cuint)::Cint
end

"""
    io_uring_register_files_sparse(ring, nr)

### Prototype
```c
int io_uring_register_files_sparse(struct io_uring *ring, unsigned nr);
```
"""
function io_uring_register_files_sparse(ring, nr)
    @ccall liburing.io_uring_register_files_sparse(ring::Ptr{io_uring}, nr::Cuint)::Cint
end

"""
    io_uring_register_files_update_tag(ring, off, files, tags, nr_files)

### Prototype
```c
int io_uring_register_files_update_tag(struct io_uring *ring, unsigned off, const int *files, const __u64 *tags, unsigned nr_files);
```
"""
function io_uring_register_files_update_tag(ring, off, files, tags, nr_files)
    @ccall liburing.io_uring_register_files_update_tag(ring::Ptr{io_uring}, off::Cuint, files::Ptr{Cint}, tags::Ptr{__u64}, nr_files::Cuint)::Cint
end

"""
    io_uring_unregister_files(ring)

### Prototype
```c
int io_uring_unregister_files(struct io_uring *ring);
```
"""
function io_uring_unregister_files(ring)
    @ccall liburing.io_uring_unregister_files(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_register_files_update(ring, off, files, nr_files)

### Prototype
```c
int io_uring_register_files_update(struct io_uring *ring, unsigned off, const int *files, unsigned nr_files);
```
"""
function io_uring_register_files_update(ring, off, files, nr_files)
    @ccall liburing.io_uring_register_files_update(ring::Ptr{io_uring}, off::Cuint, files::Ptr{Cint}, nr_files::Cuint)::Cint
end

"""
    io_uring_register_eventfd(ring, fd)

### Prototype
```c
int io_uring_register_eventfd(struct io_uring *ring, int fd);
```
"""
function io_uring_register_eventfd(ring, fd)
    @ccall liburing.io_uring_register_eventfd(ring::Ptr{io_uring}, fd::Cint)::Cint
end

"""
    io_uring_register_eventfd_async(ring, fd)

### Prototype
```c
int io_uring_register_eventfd_async(struct io_uring *ring, int fd);
```
"""
function io_uring_register_eventfd_async(ring, fd)
    @ccall liburing.io_uring_register_eventfd_async(ring::Ptr{io_uring}, fd::Cint)::Cint
end

"""
    io_uring_unregister_eventfd(ring)

### Prototype
```c
int io_uring_unregister_eventfd(struct io_uring *ring);
```
"""
function io_uring_unregister_eventfd(ring)
    @ccall liburing.io_uring_unregister_eventfd(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_register_probe(ring, p, nr)

### Prototype
```c
int io_uring_register_probe(struct io_uring *ring, struct io_uring_probe *p, unsigned nr);
```
"""
function io_uring_register_probe(ring, p, nr)
    @ccall liburing.io_uring_register_probe(ring::Ptr{io_uring}, p::Ptr{io_uring_probe}, nr::Cuint)::Cint
end

"""
    io_uring_register_personality(ring)

### Prototype
```c
int io_uring_register_personality(struct io_uring *ring);
```
"""
function io_uring_register_personality(ring)
    @ccall liburing.io_uring_register_personality(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_unregister_personality(ring, id)

### Prototype
```c
int io_uring_unregister_personality(struct io_uring *ring, int id);
```
"""
function io_uring_unregister_personality(ring, id)
    @ccall liburing.io_uring_unregister_personality(ring::Ptr{io_uring}, id::Cint)::Cint
end

"""
    io_uring_register_restrictions(ring, res, nr_res)

### Prototype
```c
int io_uring_register_restrictions(struct io_uring *ring, struct io_uring_restriction *res, unsigned int nr_res);
```
"""
function io_uring_register_restrictions(ring, res, nr_res)
    @ccall liburing.io_uring_register_restrictions(ring::Ptr{io_uring}, res::Ptr{io_uring_restriction}, nr_res::Cuint)::Cint
end

"""
    io_uring_enable_rings(ring)

### Prototype
```c
int io_uring_enable_rings(struct io_uring *ring);
```
"""
function io_uring_enable_rings(ring)
    @ccall liburing.io_uring_enable_rings(ring::Ptr{io_uring})::Cint
end

"""
    __io_uring_sqring_wait(ring)

### Prototype
```c
int __io_uring_sqring_wait(struct io_uring *ring);
```
"""
function __io_uring_sqring_wait(ring)
    @ccall liburing.__io_uring_sqring_wait(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_unregister_iowq_aff(ring)

### Prototype
```c
int io_uring_unregister_iowq_aff(struct io_uring *ring);
```
"""
function io_uring_unregister_iowq_aff(ring)
    @ccall liburing.io_uring_unregister_iowq_aff(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_register_iowq_max_workers(ring, values)

### Prototype
```c
int io_uring_register_iowq_max_workers(struct io_uring *ring, unsigned int *values);
```
"""
function io_uring_register_iowq_max_workers(ring, values)
    @ccall liburing.io_uring_register_iowq_max_workers(ring::Ptr{io_uring}, values::Ptr{Cuint})::Cint
end

"""
    io_uring_register_ring_fd(ring)

### Prototype
```c
int io_uring_register_ring_fd(struct io_uring *ring);
```
"""
function io_uring_register_ring_fd(ring)
    @ccall liburing.io_uring_register_ring_fd(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_unregister_ring_fd(ring)

### Prototype
```c
int io_uring_unregister_ring_fd(struct io_uring *ring);
```
"""
function io_uring_unregister_ring_fd(ring)
    @ccall liburing.io_uring_unregister_ring_fd(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_close_ring_fd(ring)

### Prototype
```c
int io_uring_close_ring_fd(struct io_uring *ring);
```
"""
function io_uring_close_ring_fd(ring)
    @ccall liburing.io_uring_close_ring_fd(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_register_buf_ring(ring, reg, flags)

### Prototype
```c
int io_uring_register_buf_ring(struct io_uring *ring, struct io_uring_buf_reg *reg, unsigned int flags);
```
"""
function io_uring_register_buf_ring(ring, reg, flags)
    @ccall liburing.io_uring_register_buf_ring(ring::Ptr{io_uring}, reg::Ptr{io_uring_buf_reg}, flags::Cuint)::Cint
end

"""
    io_uring_unregister_buf_ring(ring, bgid)

### Prototype
```c
int io_uring_unregister_buf_ring(struct io_uring *ring, int bgid);
```
"""
function io_uring_unregister_buf_ring(ring, bgid)
    @ccall liburing.io_uring_unregister_buf_ring(ring::Ptr{io_uring}, bgid::Cint)::Cint
end

"""
    io_uring_buf_ring_head(ring, buf_group, head)

### Prototype
```c
int io_uring_buf_ring_head(struct io_uring *ring, int buf_group, uint16_t *head);
```
"""
function io_uring_buf_ring_head(ring, buf_group, head)
    @ccall liburing.io_uring_buf_ring_head(ring::Ptr{io_uring}, buf_group::Cint, head::Ptr{UInt16})::Cint
end

"""
    io_uring_register_sync_cancel(ring, reg)

### Prototype
```c
int io_uring_register_sync_cancel(struct io_uring *ring, struct io_uring_sync_cancel_reg *reg);
```
"""
function io_uring_register_sync_cancel(ring, reg)
    @ccall liburing.io_uring_register_sync_cancel(ring::Ptr{io_uring}, reg::Ptr{io_uring_sync_cancel_reg})::Cint
end

"""
    io_uring_register_sync_msg(sqe)

### Prototype
```c
int io_uring_register_sync_msg(struct io_uring_sqe *sqe);
```
"""
function io_uring_register_sync_msg(sqe)
    @ccall liburing.io_uring_register_sync_msg(sqe::Ptr{io_uring_sqe})::Cint
end

"""
    io_uring_register_file_alloc_range(ring, off, len)

### Prototype
```c
int io_uring_register_file_alloc_range(struct io_uring *ring, unsigned off, unsigned len);
```
"""
function io_uring_register_file_alloc_range(ring, off, len)
    @ccall liburing.io_uring_register_file_alloc_range(ring::Ptr{io_uring}, off::Cuint, len::Cuint)::Cint
end

"""
    io_uring_register_napi(ring, napi)

### Prototype
```c
int io_uring_register_napi(struct io_uring *ring, struct io_uring_napi *napi);
```
"""
function io_uring_register_napi(ring, napi)
    @ccall liburing.io_uring_register_napi(ring::Ptr{io_uring}, napi::Ptr{io_uring_napi})::Cint
end

"""
    io_uring_unregister_napi(ring, napi)

### Prototype
```c
int io_uring_unregister_napi(struct io_uring *ring, struct io_uring_napi *napi);
```
"""
function io_uring_unregister_napi(ring, napi)
    @ccall liburing.io_uring_unregister_napi(ring::Ptr{io_uring}, napi::Ptr{io_uring_napi})::Cint
end

"""
    io_uring_register_ifq(ring, reg)

### Prototype
```c
int io_uring_register_ifq(struct io_uring *ring, struct io_uring_zcrx_ifq_reg *reg);
```
"""
function io_uring_register_ifq(ring, reg)
    @ccall liburing.io_uring_register_ifq(ring::Ptr{io_uring}, reg::Ptr{io_uring_zcrx_ifq_reg})::Cint
end

"""
    io_uring_register_clock(ring, arg)

### Prototype
```c
int io_uring_register_clock(struct io_uring *ring, struct io_uring_clock_register *arg);
```
"""
function io_uring_register_clock(ring, arg)
    @ccall liburing.io_uring_register_clock(ring::Ptr{io_uring}, arg::Ptr{io_uring_clock_register})::Cint
end

"""
    io_uring_get_events(ring)

### Prototype
```c
int io_uring_get_events(struct io_uring *ring);
```
"""
function io_uring_get_events(ring)
    @ccall liburing.io_uring_get_events(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_submit_and_get_events(ring)

### Prototype
```c
int io_uring_submit_and_get_events(struct io_uring *ring);
```
"""
function io_uring_submit_and_get_events(ring)
    @ccall liburing.io_uring_submit_and_get_events(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_enter(fd, to_submit, min_complete, flags, sig)

### Prototype
```c
int io_uring_enter(unsigned int fd, unsigned int to_submit, unsigned int min_complete, unsigned int flags, sigset_t *sig);
```
"""
function io_uring_enter(fd, to_submit, min_complete, flags, sig)
    @ccall liburing.io_uring_enter(fd::Cuint, to_submit::Cuint, min_complete::Cuint, flags::Cuint, sig::Ptr{sigset_t})::Cint
end

"""
    io_uring_enter2(fd, to_submit, min_complete, flags, arg, sz)

### Prototype
```c
int io_uring_enter2(unsigned int fd, unsigned int to_submit, unsigned int min_complete, unsigned int flags, void *arg, size_t sz);
```
"""
function io_uring_enter2(fd, to_submit, min_complete, flags, arg, sz)
    @ccall liburing.io_uring_enter2(fd::Cuint, to_submit::Cuint, min_complete::Cuint, flags::Cuint, arg::Ptr{Cvoid}, sz::Csize_t)::Cint
end

"""
    io_uring_setup(entries, p)

### Prototype
```c
int io_uring_setup(unsigned int entries, struct io_uring_params *p);
```
"""
function io_uring_setup(entries, p)
    @ccall liburing.io_uring_setup(entries::Cuint, p::Ptr{io_uring_params})::Cint
end

"""
    io_uring_register(fd, opcode, arg, nr_args)

### Prototype
```c
int io_uring_register(unsigned int fd, unsigned int opcode, const void *arg, unsigned int nr_args);
```
"""
function io_uring_register(fd, opcode, arg, nr_args)
    @ccall liburing.io_uring_register(fd::Cuint, opcode::Cuint, arg::Ptr{Cvoid}, nr_args::Cuint)::Cint
end

"""
    io_uring_register_region(ring, reg)

### Prototype
```c
int io_uring_register_region(struct io_uring *ring, struct io_uring_mem_region_reg *reg);
```
"""
function io_uring_register_region(ring, reg)
    @ccall liburing.io_uring_register_region(ring::Ptr{io_uring}, reg::Ptr{io_uring_mem_region_reg})::Cint
end

"""
    io_uring_setup_buf_ring(ring, nentries, bgid, flags, err)

### Prototype
```c
struct io_uring_buf_ring *io_uring_setup_buf_ring(struct io_uring *ring, unsigned int nentries, int bgid, unsigned int flags, int *err);
```
"""
function io_uring_setup_buf_ring(ring, nentries, bgid, flags, err)
    @ccall liburing.io_uring_setup_buf_ring(ring::Ptr{io_uring}, nentries::Cuint, bgid::Cint, flags::Cuint, err::Ptr{Cint})::Ptr{io_uring_buf_ring}
end

"""
    io_uring_free_buf_ring(ring, br, nentries, bgid)

### Prototype
```c
int io_uring_free_buf_ring(struct io_uring *ring, struct io_uring_buf_ring *br, unsigned int nentries, int bgid);
```
"""
function io_uring_free_buf_ring(ring, br, nentries, bgid)
    @ccall liburing.io_uring_free_buf_ring(ring::Ptr{io_uring}, br::Ptr{io_uring_buf_ring}, nentries::Cuint, bgid::Cint)::Cint
end

"""
    __io_uring_get_cqe(ring, cqe_ptr, submit, wait_nr, sigmask)

### Prototype
```c
int __io_uring_get_cqe(struct io_uring *ring, struct io_uring_cqe **cqe_ptr, unsigned submit, unsigned wait_nr, sigset_t *sigmask);
```
"""
function __io_uring_get_cqe(ring, cqe_ptr, submit, wait_nr, sigmask)
    @ccall liburing.__io_uring_get_cqe(ring::Ptr{io_uring}, cqe_ptr::Ptr{Ptr{io_uring_cqe}}, submit::Cuint, wait_nr::Cuint, sigmask::Ptr{sigset_t})::Cint
end

"""
    io_uring_set_iowait(ring, enable_iowait)

### Prototype
```c
int io_uring_set_iowait(struct io_uring *ring, bool enable_iowait);
```
"""
function io_uring_set_iowait(ring, enable_iowait)
    @ccall liburing.io_uring_set_iowait(ring::Ptr{io_uring}, enable_iowait::Bool)::Cint
end

"""
    io_uring_cqe_shift_from_flags(flags)

### Prototype
```c
IOURINGINLINE unsigned io_uring_cqe_shift_from_flags(unsigned flags);
```
"""
function io_uring_cqe_shift_from_flags(flags)
    @ccall liburing.io_uring_cqe_shift_from_flags(flags::Cuint)::Cuint
end

"""
    io_uring_cqe_shift(ring)

### Prototype
```c
IOURINGINLINE unsigned io_uring_cqe_shift(const struct io_uring *ring);
```
"""
function io_uring_cqe_shift(ring)
    @ccall liburing.io_uring_cqe_shift(ring::Ptr{io_uring})::Cuint
end

"""
    io_uring_cq_advance(ring, nr)

### Prototype
```c
IOURINGINLINE void io_uring_cq_advance(struct io_uring *ring, unsigned nr);
```
"""
function io_uring_cq_advance(ring, nr)
    @ccall liburing.io_uring_cq_advance(ring::Ptr{io_uring}, nr::Cuint)::Cvoid
end

"""
    io_uring_cqe_seen(ring, cqe)

### Prototype
```c
IOURINGINLINE void io_uring_cqe_seen(struct io_uring *ring, struct io_uring_cqe *cqe);
```
"""
function io_uring_cqe_seen(ring, cqe)
    @ccall liburing.io_uring_cqe_seen(ring::Ptr{io_uring}, cqe::Ptr{io_uring_cqe})::Cvoid
end

"""
    io_uring_sqe_set_data(sqe, data)

### Prototype
```c
IOURINGINLINE void io_uring_sqe_set_data(struct io_uring_sqe *sqe, void *data);
```
"""
function io_uring_sqe_set_data(sqe, data)
    @ccall liburing.io_uring_sqe_set_data(sqe::Ptr{io_uring_sqe}, data::Ptr{Cvoid})::Cvoid
end

"""
    io_uring_cqe_get_data(cqe)

### Prototype
```c
IOURINGINLINE void *io_uring_cqe_get_data(const struct io_uring_cqe *cqe);
```
"""
function io_uring_cqe_get_data(cqe)
    @ccall liburing.io_uring_cqe_get_data(cqe::Ptr{io_uring_cqe})::Ptr{Cvoid}
end

"""
    io_uring_sqe_set_data64(sqe, data)

### Prototype
```c
IOURINGINLINE void io_uring_sqe_set_data64(struct io_uring_sqe *sqe, __u64 data);
```
"""
function io_uring_sqe_set_data64(sqe, data)
    @ccall liburing.io_uring_sqe_set_data64(sqe::Ptr{io_uring_sqe}, data::__u64)::Cvoid
end

"""
    io_uring_cqe_get_data64(cqe)

### Prototype
```c
IOURINGINLINE __u64 io_uring_cqe_get_data64(const struct io_uring_cqe *cqe);
```
"""
function io_uring_cqe_get_data64(cqe)
    @ccall liburing.io_uring_cqe_get_data64(cqe::Ptr{io_uring_cqe})::__u64
end

"""
    io_uring_sqe_set_flags(sqe, flags)

### Prototype
```c
IOURINGINLINE void io_uring_sqe_set_flags(struct io_uring_sqe *sqe, unsigned flags);
```
"""
function io_uring_sqe_set_flags(sqe, flags)
    @ccall liburing.io_uring_sqe_set_flags(sqe::Ptr{io_uring_sqe}, flags::Cuint)::Cvoid
end

"""
    io_uring_sqe_set_buf_group(sqe, bgid)

### Prototype
```c
IOURINGINLINE void io_uring_sqe_set_buf_group(struct io_uring_sqe *sqe, int bgid);
```
"""
function io_uring_sqe_set_buf_group(sqe, bgid)
    @ccall liburing.io_uring_sqe_set_buf_group(sqe::Ptr{io_uring_sqe}, bgid::Cint)::Cvoid
end

"""
    __io_uring_set_target_fixed_file(sqe, file_index)

### Prototype
```c
static inline void __io_uring_set_target_fixed_file(struct io_uring_sqe *sqe, unsigned int file_index);
```
"""
function __io_uring_set_target_fixed_file(sqe, file_index)
    @ccall liburing.__io_uring_set_target_fixed_file(sqe::Ptr{io_uring_sqe}, file_index::Cuint)::Cvoid
end

"""
    io_uring_initialize_sqe(sqe)

### Prototype
```c
IOURINGINLINE void io_uring_initialize_sqe(struct io_uring_sqe *sqe);
```
"""
function io_uring_initialize_sqe(sqe)
    @ccall liburing.io_uring_initialize_sqe(sqe::Ptr{io_uring_sqe})::Cvoid
end

"""
    io_uring_prep_rw(op, sqe, fd, addr, len, offset)

### Prototype
```c
IOURINGINLINE void io_uring_prep_rw(int op, struct io_uring_sqe *sqe, int fd, const void *addr, unsigned len, __u64 offset);
```
"""
function io_uring_prep_rw(op, sqe, fd, addr, len, offset)
    @ccall liburing.io_uring_prep_rw(op::Cint, sqe::Ptr{io_uring_sqe}, fd::Cint, addr::Ptr{Cvoid}, len::Cuint, offset::__u64)::Cvoid
end

"""
    io_uring_prep_splice(sqe, fd_in, off_in, fd_out, off_out, nbytes, splice_flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_splice(struct io_uring_sqe *sqe, int fd_in, int64_t off_in, int fd_out, int64_t off_out, unsigned int nbytes, unsigned int splice_flags);
```
"""
function io_uring_prep_splice(sqe, fd_in, off_in, fd_out, off_out, nbytes, splice_flags)
    @ccall liburing.io_uring_prep_splice(sqe::Ptr{io_uring_sqe}, fd_in::Cint, off_in::Int64, fd_out::Cint, off_out::Int64, nbytes::Cuint, splice_flags::Cuint)::Cvoid
end

"""
    io_uring_prep_tee(sqe, fd_in, fd_out, nbytes, splice_flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_tee(struct io_uring_sqe *sqe, int fd_in, int fd_out, unsigned int nbytes, unsigned int splice_flags);
```
"""
function io_uring_prep_tee(sqe, fd_in, fd_out, nbytes, splice_flags)
    @ccall liburing.io_uring_prep_tee(sqe::Ptr{io_uring_sqe}, fd_in::Cint, fd_out::Cint, nbytes::Cuint, splice_flags::Cuint)::Cvoid
end

"""
    io_uring_prep_readv(sqe, fd, iovecs, nr_vecs, offset)

### Prototype
```c
IOURINGINLINE void io_uring_prep_readv(struct io_uring_sqe *sqe, int fd, const struct iovec *iovecs, unsigned nr_vecs, __u64 offset);
```
"""
function io_uring_prep_readv(sqe, fd, iovecs, nr_vecs, offset)
    @ccall liburing.io_uring_prep_readv(sqe::Ptr{io_uring_sqe}, fd::Cint, iovecs::Ptr{Cvoid}, nr_vecs::Cuint, offset::__u64)::Cvoid
end

"""
    io_uring_prep_readv2(sqe, fd, iovecs, nr_vecs, offset, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_readv2(struct io_uring_sqe *sqe, int fd, const struct iovec *iovecs, unsigned nr_vecs, __u64 offset, int flags);
```
"""
function io_uring_prep_readv2(sqe, fd, iovecs, nr_vecs, offset, flags)
    @ccall liburing.io_uring_prep_readv2(sqe::Ptr{io_uring_sqe}, fd::Cint, iovecs::Ptr{Cvoid}, nr_vecs::Cuint, offset::__u64, flags::Cint)::Cvoid
end

"""
    io_uring_prep_read_fixed(sqe, fd, buf, nbytes, offset, buf_index)

### Prototype
```c
IOURINGINLINE void io_uring_prep_read_fixed(struct io_uring_sqe *sqe, int fd, void *buf, unsigned nbytes, __u64 offset, int buf_index);
```
"""
function io_uring_prep_read_fixed(sqe, fd, buf, nbytes, offset, buf_index)
    @ccall liburing.io_uring_prep_read_fixed(sqe::Ptr{io_uring_sqe}, fd::Cint, buf::Ptr{Cvoid}, nbytes::Cuint, offset::__u64, buf_index::Cint)::Cvoid
end

"""
    io_uring_prep_readv_fixed(sqe, fd, iovecs, nr_vecs, offset, flags, buf_index)

### Prototype
```c
IOURINGINLINE void io_uring_prep_readv_fixed(struct io_uring_sqe *sqe, int fd, const struct iovec *iovecs, unsigned nr_vecs, __u64 offset, int flags, int buf_index);
```
"""
function io_uring_prep_readv_fixed(sqe, fd, iovecs, nr_vecs, offset, flags, buf_index)
    @ccall liburing.io_uring_prep_readv_fixed(sqe::Ptr{io_uring_sqe}, fd::Cint, iovecs::Ptr{Cvoid}, nr_vecs::Cuint, offset::__u64, flags::Cint, buf_index::Cint)::Cvoid
end

"""
    io_uring_prep_writev(sqe, fd, iovecs, nr_vecs, offset)

### Prototype
```c
IOURINGINLINE void io_uring_prep_writev(struct io_uring_sqe *sqe, int fd, const struct iovec *iovecs, unsigned nr_vecs, __u64 offset);
```
"""
function io_uring_prep_writev(sqe, fd, iovecs, nr_vecs, offset)
    @ccall liburing.io_uring_prep_writev(sqe::Ptr{io_uring_sqe}, fd::Cint, iovecs::Ptr{Cvoid}, nr_vecs::Cuint, offset::__u64)::Cvoid
end

"""
    io_uring_prep_writev2(sqe, fd, iovecs, nr_vecs, offset, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_writev2(struct io_uring_sqe *sqe, int fd, const struct iovec *iovecs, unsigned nr_vecs, __u64 offset, int flags);
```
"""
function io_uring_prep_writev2(sqe, fd, iovecs, nr_vecs, offset, flags)
    @ccall liburing.io_uring_prep_writev2(sqe::Ptr{io_uring_sqe}, fd::Cint, iovecs::Ptr{Cvoid}, nr_vecs::Cuint, offset::__u64, flags::Cint)::Cvoid
end

"""
    io_uring_prep_write_fixed(sqe, fd, buf, nbytes, offset, buf_index)

### Prototype
```c
IOURINGINLINE void io_uring_prep_write_fixed(struct io_uring_sqe *sqe, int fd, const void *buf, unsigned nbytes, __u64 offset, int buf_index);
```
"""
function io_uring_prep_write_fixed(sqe, fd, buf, nbytes, offset, buf_index)
    @ccall liburing.io_uring_prep_write_fixed(sqe::Ptr{io_uring_sqe}, fd::Cint, buf::Ptr{Cvoid}, nbytes::Cuint, offset::__u64, buf_index::Cint)::Cvoid
end

"""
    io_uring_prep_writev_fixed(sqe, fd, iovecs, nr_vecs, offset, flags, buf_index)

### Prototype
```c
IOURINGINLINE void io_uring_prep_writev_fixed(struct io_uring_sqe *sqe, int fd, const struct iovec *iovecs, unsigned nr_vecs, __u64 offset, int flags, int buf_index);
```
"""
function io_uring_prep_writev_fixed(sqe, fd, iovecs, nr_vecs, offset, flags, buf_index)
    @ccall liburing.io_uring_prep_writev_fixed(sqe::Ptr{io_uring_sqe}, fd::Cint, iovecs::Ptr{Cvoid}, nr_vecs::Cuint, offset::__u64, flags::Cint, buf_index::Cint)::Cvoid
end

"""
    io_uring_prep_recvmsg(sqe, fd, msg, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_recvmsg(struct io_uring_sqe *sqe, int fd, struct msghdr *msg, unsigned flags);
```
"""
function io_uring_prep_recvmsg(sqe, fd, msg, flags)
    @ccall liburing.io_uring_prep_recvmsg(sqe::Ptr{io_uring_sqe}, fd::Cint, msg::Ptr{Cvoid}, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_recvmsg_multishot(sqe, fd, msg, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_recvmsg_multishot(struct io_uring_sqe *sqe, int fd, struct msghdr *msg, unsigned flags);
```
"""
function io_uring_prep_recvmsg_multishot(sqe, fd, msg, flags)
    @ccall liburing.io_uring_prep_recvmsg_multishot(sqe::Ptr{io_uring_sqe}, fd::Cint, msg::Ptr{Cvoid}, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_sendmsg(sqe, fd, msg, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_sendmsg(struct io_uring_sqe *sqe, int fd, const struct msghdr *msg, unsigned flags);
```
"""
function io_uring_prep_sendmsg(sqe, fd, msg, flags)
    @ccall liburing.io_uring_prep_sendmsg(sqe::Ptr{io_uring_sqe}, fd::Cint, msg::Ptr{Cvoid}, flags::Cuint)::Cvoid
end

"""
    __io_uring_prep_poll_mask(poll_mask)

### Prototype
```c
static inline unsigned __io_uring_prep_poll_mask(unsigned poll_mask);
```
"""
function __io_uring_prep_poll_mask(poll_mask)
    @ccall liburing.__io_uring_prep_poll_mask(poll_mask::Cuint)::Cuint
end

"""
    io_uring_prep_poll_add(sqe, fd, poll_mask)

### Prototype
```c
IOURINGINLINE void io_uring_prep_poll_add(struct io_uring_sqe *sqe, int fd, unsigned poll_mask);
```
"""
function io_uring_prep_poll_add(sqe, fd, poll_mask)
    @ccall liburing.io_uring_prep_poll_add(sqe::Ptr{io_uring_sqe}, fd::Cint, poll_mask::Cuint)::Cvoid
end

"""
    io_uring_prep_poll_multishot(sqe, fd, poll_mask)

### Prototype
```c
IOURINGINLINE void io_uring_prep_poll_multishot(struct io_uring_sqe *sqe, int fd, unsigned poll_mask);
```
"""
function io_uring_prep_poll_multishot(sqe, fd, poll_mask)
    @ccall liburing.io_uring_prep_poll_multishot(sqe::Ptr{io_uring_sqe}, fd::Cint, poll_mask::Cuint)::Cvoid
end

"""
    io_uring_prep_poll_remove(sqe, user_data)

### Prototype
```c
IOURINGINLINE void io_uring_prep_poll_remove(struct io_uring_sqe *sqe, __u64 user_data);
```
"""
function io_uring_prep_poll_remove(sqe, user_data)
    @ccall liburing.io_uring_prep_poll_remove(sqe::Ptr{io_uring_sqe}, user_data::__u64)::Cvoid
end

"""
    io_uring_prep_poll_update(sqe, old_user_data, new_user_data, poll_mask, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_poll_update(struct io_uring_sqe *sqe, __u64 old_user_data, __u64 new_user_data, unsigned poll_mask, unsigned flags);
```
"""
function io_uring_prep_poll_update(sqe, old_user_data, new_user_data, poll_mask, flags)
    @ccall liburing.io_uring_prep_poll_update(sqe::Ptr{io_uring_sqe}, old_user_data::__u64, new_user_data::__u64, poll_mask::Cuint, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_fsync(sqe, fd, fsync_flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_fsync(struct io_uring_sqe *sqe, int fd, unsigned fsync_flags);
```
"""
function io_uring_prep_fsync(sqe, fd, fsync_flags)
    @ccall liburing.io_uring_prep_fsync(sqe::Ptr{io_uring_sqe}, fd::Cint, fsync_flags::Cuint)::Cvoid
end

"""
    io_uring_prep_nop(sqe)

### Prototype
```c
IOURINGINLINE void io_uring_prep_nop(struct io_uring_sqe *sqe);
```
"""
function io_uring_prep_nop(sqe)
    @ccall liburing.io_uring_prep_nop(sqe::Ptr{io_uring_sqe})::Cvoid
end

"""
    io_uring_prep_timeout(sqe, ts, count, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_timeout(struct io_uring_sqe *sqe, struct __kernel_timespec *ts, unsigned count, unsigned flags);
```
"""
function io_uring_prep_timeout(sqe, ts, count, flags)
    @ccall liburing.io_uring_prep_timeout(sqe::Ptr{io_uring_sqe}, ts::Ptr{__kernel_timespec}, count::Cuint, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_timeout_remove(sqe, user_data, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_timeout_remove(struct io_uring_sqe *sqe, __u64 user_data, unsigned flags);
```
"""
function io_uring_prep_timeout_remove(sqe, user_data, flags)
    @ccall liburing.io_uring_prep_timeout_remove(sqe::Ptr{io_uring_sqe}, user_data::__u64, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_timeout_update(sqe, ts, user_data, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_timeout_update(struct io_uring_sqe *sqe, struct __kernel_timespec *ts, __u64 user_data, unsigned flags);
```
"""
function io_uring_prep_timeout_update(sqe, ts, user_data, flags)
    @ccall liburing.io_uring_prep_timeout_update(sqe::Ptr{io_uring_sqe}, ts::Ptr{__kernel_timespec}, user_data::__u64, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_accept(sqe, fd, addr, addrlen, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_accept(struct io_uring_sqe *sqe, int fd, struct sockaddr *addr, socklen_t *addrlen, int flags);
```
"""
function io_uring_prep_accept(sqe, fd, addr, addrlen, flags)
    @ccall liburing.io_uring_prep_accept(sqe::Ptr{io_uring_sqe}, fd::Cint, addr::Ptr{Cvoid}, addrlen::Ptr{socklen_t}, flags::Cint)::Cvoid
end

"""
    io_uring_prep_accept_direct(sqe, fd, addr, addrlen, flags, file_index)

### Prototype
```c
IOURINGINLINE void io_uring_prep_accept_direct(struct io_uring_sqe *sqe, int fd, struct sockaddr *addr, socklen_t *addrlen, int flags, unsigned int file_index);
```
"""
function io_uring_prep_accept_direct(sqe, fd, addr, addrlen, flags, file_index)
    @ccall liburing.io_uring_prep_accept_direct(sqe::Ptr{io_uring_sqe}, fd::Cint, addr::Ptr{Cvoid}, addrlen::Ptr{socklen_t}, flags::Cint, file_index::Cuint)::Cvoid
end

"""
    io_uring_prep_multishot_accept(sqe, fd, addr, addrlen, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_multishot_accept(struct io_uring_sqe *sqe, int fd, struct sockaddr *addr, socklen_t *addrlen, int flags);
```
"""
function io_uring_prep_multishot_accept(sqe, fd, addr, addrlen, flags)
    @ccall liburing.io_uring_prep_multishot_accept(sqe::Ptr{io_uring_sqe}, fd::Cint, addr::Ptr{Cvoid}, addrlen::Ptr{socklen_t}, flags::Cint)::Cvoid
end

"""
    io_uring_prep_multishot_accept_direct(sqe, fd, addr, addrlen, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_multishot_accept_direct(struct io_uring_sqe *sqe, int fd, struct sockaddr *addr, socklen_t *addrlen, int flags);
```
"""
function io_uring_prep_multishot_accept_direct(sqe, fd, addr, addrlen, flags)
    @ccall liburing.io_uring_prep_multishot_accept_direct(sqe::Ptr{io_uring_sqe}, fd::Cint, addr::Ptr{Cvoid}, addrlen::Ptr{socklen_t}, flags::Cint)::Cvoid
end

"""
    io_uring_prep_cancel64(sqe, user_data, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_cancel64(struct io_uring_sqe *sqe, __u64 user_data, int flags);
```
"""
function io_uring_prep_cancel64(sqe, user_data, flags)
    @ccall liburing.io_uring_prep_cancel64(sqe::Ptr{io_uring_sqe}, user_data::__u64, flags::Cint)::Cvoid
end

"""
    io_uring_prep_cancel(sqe, user_data, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_cancel(struct io_uring_sqe *sqe, void *user_data, int flags);
```
"""
function io_uring_prep_cancel(sqe, user_data, flags)
    @ccall liburing.io_uring_prep_cancel(sqe::Ptr{io_uring_sqe}, user_data::Ptr{Cvoid}, flags::Cint)::Cvoid
end

"""
    io_uring_prep_cancel_fd(sqe, fd, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_cancel_fd(struct io_uring_sqe *sqe, int fd, unsigned int flags);
```
"""
function io_uring_prep_cancel_fd(sqe, fd, flags)
    @ccall liburing.io_uring_prep_cancel_fd(sqe::Ptr{io_uring_sqe}, fd::Cint, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_link_timeout(sqe, ts, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_link_timeout(struct io_uring_sqe *sqe, struct __kernel_timespec *ts, unsigned flags);
```
"""
function io_uring_prep_link_timeout(sqe, ts, flags)
    @ccall liburing.io_uring_prep_link_timeout(sqe::Ptr{io_uring_sqe}, ts::Ptr{__kernel_timespec}, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_connect(sqe, fd, addr, addrlen)

### Prototype
```c
IOURINGINLINE void io_uring_prep_connect(struct io_uring_sqe *sqe, int fd, const struct sockaddr *addr, socklen_t addrlen);
```
"""
function io_uring_prep_connect(sqe, fd, addr, addrlen)
    @ccall liburing.io_uring_prep_connect(sqe::Ptr{io_uring_sqe}, fd::Cint, addr::Ptr{Cvoid}, addrlen::socklen_t)::Cvoid
end

"""
    io_uring_prep_bind(sqe, fd, addr, addrlen)

### Prototype
```c
IOURINGINLINE void io_uring_prep_bind(struct io_uring_sqe *sqe, int fd, struct sockaddr *addr, socklen_t addrlen);
```
"""
function io_uring_prep_bind(sqe, fd, addr, addrlen)
    @ccall liburing.io_uring_prep_bind(sqe::Ptr{io_uring_sqe}, fd::Cint, addr::Ptr{Cvoid}, addrlen::socklen_t)::Cvoid
end

"""
    io_uring_prep_listen(sqe, fd, backlog)

### Prototype
```c
IOURINGINLINE void io_uring_prep_listen(struct io_uring_sqe *sqe, int fd, int backlog);
```
"""
function io_uring_prep_listen(sqe, fd, backlog)
    @ccall liburing.io_uring_prep_listen(sqe::Ptr{io_uring_sqe}, fd::Cint, backlog::Cint)::Cvoid
end

const epoll_event = Cvoid

"""
    io_uring_prep_epoll_wait(sqe, fd, events, maxevents, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_epoll_wait(struct io_uring_sqe *sqe, int fd, struct epoll_event *events, int maxevents, unsigned flags);
```
"""
function io_uring_prep_epoll_wait(sqe, fd, events, maxevents, flags)
    @ccall liburing.io_uring_prep_epoll_wait(sqe::Ptr{io_uring_sqe}, fd::Cint, events::Ptr{epoll_event}, maxevents::Cint, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_files_update(sqe, fds, nr_fds, offset)

### Prototype
```c
IOURINGINLINE void io_uring_prep_files_update(struct io_uring_sqe *sqe, int *fds, unsigned nr_fds, int offset);
```
"""
function io_uring_prep_files_update(sqe, fds, nr_fds, offset)
    @ccall liburing.io_uring_prep_files_update(sqe::Ptr{io_uring_sqe}, fds::Ptr{Cint}, nr_fds::Cuint, offset::Cint)::Cvoid
end

"""
    io_uring_prep_fallocate(sqe, fd, mode, offset, len)

### Prototype
```c
IOURINGINLINE void io_uring_prep_fallocate(struct io_uring_sqe *sqe, int fd, int mode, __u64 offset, __u64 len);
```
"""
function io_uring_prep_fallocate(sqe, fd, mode, offset, len)
    @ccall liburing.io_uring_prep_fallocate(sqe::Ptr{io_uring_sqe}, fd::Cint, mode::Cint, offset::__u64, len::__u64)::Cvoid
end

"""
    io_uring_prep_openat(sqe, dfd, path, flags, mode)

### Prototype
```c
IOURINGINLINE void io_uring_prep_openat(struct io_uring_sqe *sqe, int dfd, const char *path, int flags, mode_t mode);
```
"""
function io_uring_prep_openat(sqe, dfd, path, flags, mode)
    @ccall liburing.io_uring_prep_openat(sqe::Ptr{io_uring_sqe}, dfd::Cint, path::Cstring, flags::Cint, mode::mode_t)::Cvoid
end

"""
    io_uring_prep_openat_direct(sqe, dfd, path, flags, mode, file_index)

### Prototype
```c
IOURINGINLINE void io_uring_prep_openat_direct(struct io_uring_sqe *sqe, int dfd, const char *path, int flags, mode_t mode, unsigned file_index);
```
"""
function io_uring_prep_openat_direct(sqe, dfd, path, flags, mode, file_index)
    @ccall liburing.io_uring_prep_openat_direct(sqe::Ptr{io_uring_sqe}, dfd::Cint, path::Cstring, flags::Cint, mode::mode_t, file_index::Cuint)::Cvoid
end

"""
    io_uring_prep_open(sqe, path, flags, mode)

### Prototype
```c
IOURINGINLINE void io_uring_prep_open(struct io_uring_sqe *sqe, const char *path, int flags, mode_t mode);
```
"""
function io_uring_prep_open(sqe, path, flags, mode)
    @ccall liburing.io_uring_prep_open(sqe::Ptr{io_uring_sqe}, path::Cstring, flags::Cint, mode::mode_t)::Cvoid
end

"""
    io_uring_prep_open_direct(sqe, path, flags, mode, file_index)

### Prototype
```c
IOURINGINLINE void io_uring_prep_open_direct(struct io_uring_sqe *sqe, const char *path, int flags, mode_t mode, unsigned file_index);
```
"""
function io_uring_prep_open_direct(sqe, path, flags, mode, file_index)
    @ccall liburing.io_uring_prep_open_direct(sqe::Ptr{io_uring_sqe}, path::Cstring, flags::Cint, mode::mode_t, file_index::Cuint)::Cvoid
end

"""
    io_uring_prep_close(sqe, fd)

### Prototype
```c
IOURINGINLINE void io_uring_prep_close(struct io_uring_sqe *sqe, int fd);
```
"""
function io_uring_prep_close(sqe, fd)
    @ccall liburing.io_uring_prep_close(sqe::Ptr{io_uring_sqe}, fd::Cint)::Cvoid
end

"""
    io_uring_prep_close_direct(sqe, file_index)

### Prototype
```c
IOURINGINLINE void io_uring_prep_close_direct(struct io_uring_sqe *sqe, unsigned file_index);
```
"""
function io_uring_prep_close_direct(sqe, file_index)
    @ccall liburing.io_uring_prep_close_direct(sqe::Ptr{io_uring_sqe}, file_index::Cuint)::Cvoid
end

"""
    io_uring_prep_read(sqe, fd, buf, nbytes, offset)

### Prototype
```c
IOURINGINLINE void io_uring_prep_read(struct io_uring_sqe *sqe, int fd, void *buf, unsigned nbytes, __u64 offset);
```
"""
function io_uring_prep_read(sqe, fd, buf, nbytes, offset)
    @ccall liburing.io_uring_prep_read(sqe::Ptr{io_uring_sqe}, fd::Cint, buf::Ptr{Cvoid}, nbytes::Cuint, offset::__u64)::Cvoid
end

"""
    io_uring_prep_read_multishot(sqe, fd, nbytes, offset, buf_group)

### Prototype
```c
IOURINGINLINE void io_uring_prep_read_multishot(struct io_uring_sqe *sqe, int fd, unsigned nbytes, __u64 offset, int buf_group);
```
"""
function io_uring_prep_read_multishot(sqe, fd, nbytes, offset, buf_group)
    @ccall liburing.io_uring_prep_read_multishot(sqe::Ptr{io_uring_sqe}, fd::Cint, nbytes::Cuint, offset::__u64, buf_group::Cint)::Cvoid
end

"""
    io_uring_prep_write(sqe, fd, buf, nbytes, offset)

### Prototype
```c
IOURINGINLINE void io_uring_prep_write(struct io_uring_sqe *sqe, int fd, const void *buf, unsigned nbytes, __u64 offset);
```
"""
function io_uring_prep_write(sqe, fd, buf, nbytes, offset)
    @ccall liburing.io_uring_prep_write(sqe::Ptr{io_uring_sqe}, fd::Cint, buf::Ptr{Cvoid}, nbytes::Cuint, offset::__u64)::Cvoid
end

const statx = Cvoid

"""
    io_uring_prep_statx(sqe, dfd, path, flags, mask, statxbuf)

### Prototype
```c
IOURINGINLINE void io_uring_prep_statx(struct io_uring_sqe *sqe, int dfd, const char *path, int flags, unsigned mask, struct statx *statxbuf);
```
"""
function io_uring_prep_statx(sqe, dfd, path, flags, mask, statxbuf)
    @ccall liburing.io_uring_prep_statx(sqe::Ptr{io_uring_sqe}, dfd::Cint, path::Cstring, flags::Cint, mask::Cuint, statxbuf::Ptr{statx})::Cvoid
end

"""
    io_uring_prep_fadvise(sqe, fd, offset, len, advice)

### Prototype
```c
IOURINGINLINE void io_uring_prep_fadvise(struct io_uring_sqe *sqe, int fd, __u64 offset, __u32 len, int advice);
```
"""
function io_uring_prep_fadvise(sqe, fd, offset, len, advice)
    @ccall liburing.io_uring_prep_fadvise(sqe::Ptr{io_uring_sqe}, fd::Cint, offset::__u64, len::__u32, advice::Cint)::Cvoid
end

"""
    io_uring_prep_madvise(sqe, addr, length, advice)

### Prototype
```c
IOURINGINLINE void io_uring_prep_madvise(struct io_uring_sqe *sqe, void *addr, __u32 length, int advice);
```
"""
function io_uring_prep_madvise(sqe, addr, length, advice)
    @ccall liburing.io_uring_prep_madvise(sqe::Ptr{io_uring_sqe}, addr::Ptr{Cvoid}, length::__u32, advice::Cint)::Cvoid
end

"""
    io_uring_prep_fadvise64(sqe, fd, offset, len, advice)

### Prototype
```c
IOURINGINLINE void io_uring_prep_fadvise64(struct io_uring_sqe *sqe, int fd, __u64 offset, off_t len, int advice);
```
"""
function io_uring_prep_fadvise64(sqe, fd, offset, len, advice)
    @ccall liburing.io_uring_prep_fadvise64(sqe::Ptr{io_uring_sqe}, fd::Cint, offset::__u64, len::off_t, advice::Cint)::Cvoid
end

"""
    io_uring_prep_madvise64(sqe, addr, length, advice)

### Prototype
```c
IOURINGINLINE void io_uring_prep_madvise64(struct io_uring_sqe *sqe, void *addr, off_t length, int advice);
```
"""
function io_uring_prep_madvise64(sqe, addr, length, advice)
    @ccall liburing.io_uring_prep_madvise64(sqe::Ptr{io_uring_sqe}, addr::Ptr{Cvoid}, length::off_t, advice::Cint)::Cvoid
end

"""
    io_uring_prep_send(sqe, sockfd, buf, len, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_send(struct io_uring_sqe *sqe, int sockfd, const void *buf, size_t len, int flags);
```
"""
function io_uring_prep_send(sqe, sockfd, buf, len, flags)
    @ccall liburing.io_uring_prep_send(sqe::Ptr{io_uring_sqe}, sockfd::Cint, buf::Ptr{Cvoid}, len::Csize_t, flags::Cint)::Cvoid
end

"""
    io_uring_prep_send_bundle(sqe, sockfd, len, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_send_bundle(struct io_uring_sqe *sqe, int sockfd, size_t len, int flags);
```
"""
function io_uring_prep_send_bundle(sqe, sockfd, len, flags)
    @ccall liburing.io_uring_prep_send_bundle(sqe::Ptr{io_uring_sqe}, sockfd::Cint, len::Csize_t, flags::Cint)::Cvoid
end

"""
    io_uring_prep_send_set_addr(sqe, dest_addr, addr_len)

### Prototype
```c
IOURINGINLINE void io_uring_prep_send_set_addr(struct io_uring_sqe *sqe, const struct sockaddr *dest_addr, __u16 addr_len);
```
"""
function io_uring_prep_send_set_addr(sqe, dest_addr, addr_len)
    @ccall liburing.io_uring_prep_send_set_addr(sqe::Ptr{io_uring_sqe}, dest_addr::Ptr{Cvoid}, addr_len::__u16)::Cvoid
end

"""
    io_uring_prep_sendto(sqe, sockfd, buf, len, flags, addr, addrlen)

### Prototype
```c
IOURINGINLINE void io_uring_prep_sendto(struct io_uring_sqe *sqe, int sockfd, const void *buf, size_t len, int flags, const struct sockaddr *addr, socklen_t addrlen);
```
"""
function io_uring_prep_sendto(sqe, sockfd, buf, len, flags, addr, addrlen)
    @ccall liburing.io_uring_prep_sendto(sqe::Ptr{io_uring_sqe}, sockfd::Cint, buf::Ptr{Cvoid}, len::Csize_t, flags::Cint, addr::Ptr{Cvoid}, addrlen::socklen_t)::Cvoid
end

"""
    io_uring_prep_send_zc(sqe, sockfd, buf, len, flags, zc_flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_send_zc(struct io_uring_sqe *sqe, int sockfd, const void *buf, size_t len, int flags, unsigned zc_flags);
```
"""
function io_uring_prep_send_zc(sqe, sockfd, buf, len, flags, zc_flags)
    @ccall liburing.io_uring_prep_send_zc(sqe::Ptr{io_uring_sqe}, sockfd::Cint, buf::Ptr{Cvoid}, len::Csize_t, flags::Cint, zc_flags::Cuint)::Cvoid
end

"""
    io_uring_prep_send_zc_fixed(sqe, sockfd, buf, len, flags, zc_flags, buf_index)

### Prototype
```c
IOURINGINLINE void io_uring_prep_send_zc_fixed(struct io_uring_sqe *sqe, int sockfd, const void *buf, size_t len, int flags, unsigned zc_flags, unsigned buf_index);
```
"""
function io_uring_prep_send_zc_fixed(sqe, sockfd, buf, len, flags, zc_flags, buf_index)
    @ccall liburing.io_uring_prep_send_zc_fixed(sqe::Ptr{io_uring_sqe}, sockfd::Cint, buf::Ptr{Cvoid}, len::Csize_t, flags::Cint, zc_flags::Cuint, buf_index::Cuint)::Cvoid
end

"""
    io_uring_prep_sendmsg_zc(sqe, fd, msg, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_sendmsg_zc(struct io_uring_sqe *sqe, int fd, const struct msghdr *msg, unsigned flags);
```
"""
function io_uring_prep_sendmsg_zc(sqe, fd, msg, flags)
    @ccall liburing.io_uring_prep_sendmsg_zc(sqe::Ptr{io_uring_sqe}, fd::Cint, msg::Ptr{Cvoid}, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_sendmsg_zc_fixed(sqe, fd, msg, flags, buf_index)

### Prototype
```c
IOURINGINLINE void io_uring_prep_sendmsg_zc_fixed(struct io_uring_sqe *sqe, int fd, const struct msghdr *msg, unsigned flags, unsigned buf_index);
```
"""
function io_uring_prep_sendmsg_zc_fixed(sqe, fd, msg, flags, buf_index)
    @ccall liburing.io_uring_prep_sendmsg_zc_fixed(sqe::Ptr{io_uring_sqe}, fd::Cint, msg::Ptr{Cvoid}, flags::Cuint, buf_index::Cuint)::Cvoid
end

"""
    io_uring_prep_recv(sqe, sockfd, buf, len, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_recv(struct io_uring_sqe *sqe, int sockfd, void *buf, size_t len, int flags);
```
"""
function io_uring_prep_recv(sqe, sockfd, buf, len, flags)
    @ccall liburing.io_uring_prep_recv(sqe::Ptr{io_uring_sqe}, sockfd::Cint, buf::Ptr{Cvoid}, len::Csize_t, flags::Cint)::Cvoid
end

"""
    io_uring_prep_recv_multishot(sqe, sockfd, buf, len, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_recv_multishot(struct io_uring_sqe *sqe, int sockfd, void *buf, size_t len, int flags);
```
"""
function io_uring_prep_recv_multishot(sqe, sockfd, buf, len, flags)
    @ccall liburing.io_uring_prep_recv_multishot(sqe::Ptr{io_uring_sqe}, sockfd::Cint, buf::Ptr{Cvoid}, len::Csize_t, flags::Cint)::Cvoid
end

"""
    io_uring_recvmsg_validate(buf, buf_len, msgh)

### Prototype
```c
IOURINGINLINE struct io_uring_recvmsg_out * io_uring_recvmsg_validate(void *buf, int buf_len, struct msghdr *msgh);
```
"""
function io_uring_recvmsg_validate(buf, buf_len, msgh)
    @ccall liburing.io_uring_recvmsg_validate(buf::Ptr{Cvoid}, buf_len::Cint, msgh::Ptr{Cvoid})::Ptr{io_uring_recvmsg_out}
end

"""
    io_uring_recvmsg_name(o)

### Prototype
```c
IOURINGINLINE void *io_uring_recvmsg_name(struct io_uring_recvmsg_out *o);
```
"""
function io_uring_recvmsg_name(o)
    @ccall liburing.io_uring_recvmsg_name(o::Ptr{io_uring_recvmsg_out})::Ptr{Cvoid}
end

"""
    io_uring_recvmsg_cmsg_firsthdr(o, msgh)

### Prototype
```c
IOURINGINLINE struct cmsghdr * io_uring_recvmsg_cmsg_firsthdr(struct io_uring_recvmsg_out *o, struct msghdr *msgh);
```
"""
function io_uring_recvmsg_cmsg_firsthdr(o, msgh)
    @ccall liburing.io_uring_recvmsg_cmsg_firsthdr(o::Ptr{io_uring_recvmsg_out}, msgh::Ptr{Cvoid})::Ptr{Cvoid}
end

"""
    io_uring_recvmsg_cmsg_nexthdr(o, msgh, cmsg)

### Prototype
```c
IOURINGINLINE struct cmsghdr * io_uring_recvmsg_cmsg_nexthdr(struct io_uring_recvmsg_out *o, struct msghdr *msgh, struct cmsghdr *cmsg);
```
"""
function io_uring_recvmsg_cmsg_nexthdr(o, msgh, cmsg)
    @ccall liburing.io_uring_recvmsg_cmsg_nexthdr(o::Ptr{io_uring_recvmsg_out}, msgh::Ptr{Cvoid}, cmsg::Ptr{Cvoid})::Ptr{Cvoid}
end

"""
    io_uring_recvmsg_payload(o, msgh)

### Prototype
```c
IOURINGINLINE void *io_uring_recvmsg_payload(struct io_uring_recvmsg_out *o, struct msghdr *msgh);
```
"""
function io_uring_recvmsg_payload(o, msgh)
    @ccall liburing.io_uring_recvmsg_payload(o::Ptr{io_uring_recvmsg_out}, msgh::Ptr{Cvoid})::Ptr{Cvoid}
end

"""
    io_uring_recvmsg_payload_length(o, buf_len, msgh)

### Prototype
```c
IOURINGINLINE unsigned int io_uring_recvmsg_payload_length(struct io_uring_recvmsg_out *o, int buf_len, struct msghdr *msgh);
```
"""
function io_uring_recvmsg_payload_length(o, buf_len, msgh)
    @ccall liburing.io_uring_recvmsg_payload_length(o::Ptr{io_uring_recvmsg_out}, buf_len::Cint, msgh::Ptr{Cvoid})::Cuint
end

"""
    io_uring_prep_openat2(sqe, dfd, path, how)

### Prototype
```c
IOURINGINLINE void io_uring_prep_openat2(struct io_uring_sqe *sqe, int dfd, const char *path, struct open_how *how);
```
"""
function io_uring_prep_openat2(sqe, dfd, path, how)
    @ccall liburing.io_uring_prep_openat2(sqe::Ptr{io_uring_sqe}, dfd::Cint, path::Cstring, how::Ptr{open_how})::Cvoid
end

"""
    io_uring_prep_openat2_direct(sqe, dfd, path, how, file_index)

### Prototype
```c
IOURINGINLINE void io_uring_prep_openat2_direct(struct io_uring_sqe *sqe, int dfd, const char *path, struct open_how *how, unsigned file_index);
```
"""
function io_uring_prep_openat2_direct(sqe, dfd, path, how, file_index)
    @ccall liburing.io_uring_prep_openat2_direct(sqe::Ptr{io_uring_sqe}, dfd::Cint, path::Cstring, how::Ptr{open_how}, file_index::Cuint)::Cvoid
end

"""
    io_uring_prep_epoll_ctl(sqe, epfd, fd, op, ev)

### Prototype
```c
IOURINGINLINE void io_uring_prep_epoll_ctl(struct io_uring_sqe *sqe, int epfd, int fd, int op, struct epoll_event *ev);
```
"""
function io_uring_prep_epoll_ctl(sqe, epfd, fd, op, ev)
    @ccall liburing.io_uring_prep_epoll_ctl(sqe::Ptr{io_uring_sqe}, epfd::Cint, fd::Cint, op::Cint, ev::Ptr{epoll_event})::Cvoid
end

"""
    io_uring_prep_provide_buffers(sqe, addr, len, nr, bgid, bid)

### Prototype
```c
IOURINGINLINE void io_uring_prep_provide_buffers(struct io_uring_sqe *sqe, void *addr, int len, int nr, int bgid, int bid);
```
"""
function io_uring_prep_provide_buffers(sqe, addr, len, nr, bgid, bid)
    @ccall liburing.io_uring_prep_provide_buffers(sqe::Ptr{io_uring_sqe}, addr::Ptr{Cvoid}, len::Cint, nr::Cint, bgid::Cint, bid::Cint)::Cvoid
end

"""
    io_uring_prep_remove_buffers(sqe, nr, bgid)

### Prototype
```c
IOURINGINLINE void io_uring_prep_remove_buffers(struct io_uring_sqe *sqe, int nr, int bgid);
```
"""
function io_uring_prep_remove_buffers(sqe, nr, bgid)
    @ccall liburing.io_uring_prep_remove_buffers(sqe::Ptr{io_uring_sqe}, nr::Cint, bgid::Cint)::Cvoid
end

"""
    io_uring_prep_shutdown(sqe, fd, how)

### Prototype
```c
IOURINGINLINE void io_uring_prep_shutdown(struct io_uring_sqe *sqe, int fd, int how);
```
"""
function io_uring_prep_shutdown(sqe, fd, how)
    @ccall liburing.io_uring_prep_shutdown(sqe::Ptr{io_uring_sqe}, fd::Cint, how::Cint)::Cvoid
end

"""
    io_uring_prep_unlinkat(sqe, dfd, path, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_unlinkat(struct io_uring_sqe *sqe, int dfd, const char *path, int flags);
```
"""
function io_uring_prep_unlinkat(sqe, dfd, path, flags)
    @ccall liburing.io_uring_prep_unlinkat(sqe::Ptr{io_uring_sqe}, dfd::Cint, path::Cstring, flags::Cint)::Cvoid
end

"""
    io_uring_prep_unlink(sqe, path, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_unlink(struct io_uring_sqe *sqe, const char *path, int flags);
```
"""
function io_uring_prep_unlink(sqe, path, flags)
    @ccall liburing.io_uring_prep_unlink(sqe::Ptr{io_uring_sqe}, path::Cstring, flags::Cint)::Cvoid
end

"""
    io_uring_prep_renameat(sqe, olddfd, oldpath, newdfd, newpath, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_renameat(struct io_uring_sqe *sqe, int olddfd, const char *oldpath, int newdfd, const char *newpath, unsigned int flags);
```
"""
function io_uring_prep_renameat(sqe, olddfd, oldpath, newdfd, newpath, flags)
    @ccall liburing.io_uring_prep_renameat(sqe::Ptr{io_uring_sqe}, olddfd::Cint, oldpath::Cstring, newdfd::Cint, newpath::Cstring, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_rename(sqe, oldpath, newpath)

### Prototype
```c
IOURINGINLINE void io_uring_prep_rename(struct io_uring_sqe *sqe, const char *oldpath, const char *newpath);
```
"""
function io_uring_prep_rename(sqe, oldpath, newpath)
    @ccall liburing.io_uring_prep_rename(sqe::Ptr{io_uring_sqe}, oldpath::Cstring, newpath::Cstring)::Cvoid
end

"""
    io_uring_prep_sync_file_range(sqe, fd, len, offset, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_sync_file_range(struct io_uring_sqe *sqe, int fd, unsigned len, __u64 offset, int flags);
```
"""
function io_uring_prep_sync_file_range(sqe, fd, len, offset, flags)
    @ccall liburing.io_uring_prep_sync_file_range(sqe::Ptr{io_uring_sqe}, fd::Cint, len::Cuint, offset::__u64, flags::Cint)::Cvoid
end

"""
    io_uring_prep_mkdirat(sqe, dfd, path, mode)

### Prototype
```c
IOURINGINLINE void io_uring_prep_mkdirat(struct io_uring_sqe *sqe, int dfd, const char *path, mode_t mode);
```
"""
function io_uring_prep_mkdirat(sqe, dfd, path, mode)
    @ccall liburing.io_uring_prep_mkdirat(sqe::Ptr{io_uring_sqe}, dfd::Cint, path::Cstring, mode::mode_t)::Cvoid
end

"""
    io_uring_prep_mkdir(sqe, path, mode)

### Prototype
```c
IOURINGINLINE void io_uring_prep_mkdir(struct io_uring_sqe *sqe, const char *path, mode_t mode);
```
"""
function io_uring_prep_mkdir(sqe, path, mode)
    @ccall liburing.io_uring_prep_mkdir(sqe::Ptr{io_uring_sqe}, path::Cstring, mode::mode_t)::Cvoid
end

"""
    io_uring_prep_symlinkat(sqe, target, newdirfd, linkpath)

### Prototype
```c
IOURINGINLINE void io_uring_prep_symlinkat(struct io_uring_sqe *sqe, const char *target, int newdirfd, const char *linkpath);
```
"""
function io_uring_prep_symlinkat(sqe, target, newdirfd, linkpath)
    @ccall liburing.io_uring_prep_symlinkat(sqe::Ptr{io_uring_sqe}, target::Cstring, newdirfd::Cint, linkpath::Cstring)::Cvoid
end

"""
    io_uring_prep_symlink(sqe, target, linkpath)

### Prototype
```c
IOURINGINLINE void io_uring_prep_symlink(struct io_uring_sqe *sqe, const char *target, const char *linkpath);
```
"""
function io_uring_prep_symlink(sqe, target, linkpath)
    @ccall liburing.io_uring_prep_symlink(sqe::Ptr{io_uring_sqe}, target::Cstring, linkpath::Cstring)::Cvoid
end

"""
    io_uring_prep_linkat(sqe, olddfd, oldpath, newdfd, newpath, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_linkat(struct io_uring_sqe *sqe, int olddfd, const char *oldpath, int newdfd, const char *newpath, int flags);
```
"""
function io_uring_prep_linkat(sqe, olddfd, oldpath, newdfd, newpath, flags)
    @ccall liburing.io_uring_prep_linkat(sqe::Ptr{io_uring_sqe}, olddfd::Cint, oldpath::Cstring, newdfd::Cint, newpath::Cstring, flags::Cint)::Cvoid
end

"""
    io_uring_prep_link(sqe, oldpath, newpath, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_link(struct io_uring_sqe *sqe, const char *oldpath, const char *newpath, int flags);
```
"""
function io_uring_prep_link(sqe, oldpath, newpath, flags)
    @ccall liburing.io_uring_prep_link(sqe::Ptr{io_uring_sqe}, oldpath::Cstring, newpath::Cstring, flags::Cint)::Cvoid
end

"""
    io_uring_prep_msg_ring_cqe_flags(sqe, fd, len, data, flags, cqe_flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_msg_ring_cqe_flags(struct io_uring_sqe *sqe, int fd, unsigned int len, __u64 data, unsigned int flags, unsigned int cqe_flags);
```
"""
function io_uring_prep_msg_ring_cqe_flags(sqe, fd, len, data, flags, cqe_flags)
    @ccall liburing.io_uring_prep_msg_ring_cqe_flags(sqe::Ptr{io_uring_sqe}, fd::Cint, len::Cuint, data::__u64, flags::Cuint, cqe_flags::Cuint)::Cvoid
end

"""
    io_uring_prep_msg_ring(sqe, fd, len, data, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_msg_ring(struct io_uring_sqe *sqe, int fd, unsigned int len, __u64 data, unsigned int flags);
```
"""
function io_uring_prep_msg_ring(sqe, fd, len, data, flags)
    @ccall liburing.io_uring_prep_msg_ring(sqe::Ptr{io_uring_sqe}, fd::Cint, len::Cuint, data::__u64, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_msg_ring_fd(sqe, fd, source_fd, target_fd, data, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_msg_ring_fd(struct io_uring_sqe *sqe, int fd, int source_fd, int target_fd, __u64 data, unsigned int flags);
```
"""
function io_uring_prep_msg_ring_fd(sqe, fd, source_fd, target_fd, data, flags)
    @ccall liburing.io_uring_prep_msg_ring_fd(sqe::Ptr{io_uring_sqe}, fd::Cint, source_fd::Cint, target_fd::Cint, data::__u64, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_msg_ring_fd_alloc(sqe, fd, source_fd, data, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_msg_ring_fd_alloc(struct io_uring_sqe *sqe, int fd, int source_fd, __u64 data, unsigned int flags);
```
"""
function io_uring_prep_msg_ring_fd_alloc(sqe, fd, source_fd, data, flags)
    @ccall liburing.io_uring_prep_msg_ring_fd_alloc(sqe::Ptr{io_uring_sqe}, fd::Cint, source_fd::Cint, data::__u64, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_getxattr(sqe, name, value, path, len)

### Prototype
```c
IOURINGINLINE void io_uring_prep_getxattr(struct io_uring_sqe *sqe, const char *name, char *value, const char *path, unsigned int len);
```
"""
function io_uring_prep_getxattr(sqe, name, value, path, len)
    @ccall liburing.io_uring_prep_getxattr(sqe::Ptr{io_uring_sqe}, name::Cstring, value::Cstring, path::Cstring, len::Cuint)::Cvoid
end

"""
    io_uring_prep_setxattr(sqe, name, value, path, flags, len)

### Prototype
```c
IOURINGINLINE void io_uring_prep_setxattr(struct io_uring_sqe *sqe, const char *name, const char *value, const char *path, int flags, unsigned int len);
```
"""
function io_uring_prep_setxattr(sqe, name, value, path, flags, len)
    @ccall liburing.io_uring_prep_setxattr(sqe::Ptr{io_uring_sqe}, name::Cstring, value::Cstring, path::Cstring, flags::Cint, len::Cuint)::Cvoid
end

"""
    io_uring_prep_fgetxattr(sqe, fd, name, value, len)

### Prototype
```c
IOURINGINLINE void io_uring_prep_fgetxattr(struct io_uring_sqe *sqe, int fd, const char *name, char *value, unsigned int len);
```
"""
function io_uring_prep_fgetxattr(sqe, fd, name, value, len)
    @ccall liburing.io_uring_prep_fgetxattr(sqe::Ptr{io_uring_sqe}, fd::Cint, name::Cstring, value::Cstring, len::Cuint)::Cvoid
end

"""
    io_uring_prep_fsetxattr(sqe, fd, name, value, flags, len)

### Prototype
```c
IOURINGINLINE void io_uring_prep_fsetxattr(struct io_uring_sqe *sqe, int fd, const char *name, const char *value, int flags, unsigned int len);
```
"""
function io_uring_prep_fsetxattr(sqe, fd, name, value, flags, len)
    @ccall liburing.io_uring_prep_fsetxattr(sqe::Ptr{io_uring_sqe}, fd::Cint, name::Cstring, value::Cstring, flags::Cint, len::Cuint)::Cvoid
end

"""
    io_uring_prep_socket(sqe, domain, type, protocol, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_socket(struct io_uring_sqe *sqe, int domain, int type, int protocol, unsigned int flags);
```
"""
function io_uring_prep_socket(sqe, domain, type, protocol, flags)
    @ccall liburing.io_uring_prep_socket(sqe::Ptr{io_uring_sqe}, domain::Cint, type::Cint, protocol::Cint, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_socket_direct(sqe, domain, type, protocol, file_index, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_socket_direct(struct io_uring_sqe *sqe, int domain, int type, int protocol, unsigned file_index, unsigned int flags);
```
"""
function io_uring_prep_socket_direct(sqe, domain, type, protocol, file_index, flags)
    @ccall liburing.io_uring_prep_socket_direct(sqe::Ptr{io_uring_sqe}, domain::Cint, type::Cint, protocol::Cint, file_index::Cuint, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_socket_direct_alloc(sqe, domain, type, protocol, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_socket_direct_alloc(struct io_uring_sqe *sqe, int domain, int type, int protocol, unsigned int flags);
```
"""
function io_uring_prep_socket_direct_alloc(sqe, domain, type, protocol, flags)
    @ccall liburing.io_uring_prep_socket_direct_alloc(sqe::Ptr{io_uring_sqe}, domain::Cint, type::Cint, protocol::Cint, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_cmd_sock(sqe, cmd_op, fd, level, optname, optval, optlen)

### Prototype
```c
IOURINGINLINE void io_uring_prep_cmd_sock(struct io_uring_sqe *sqe, int cmd_op, int fd, int level, int optname, void *optval, int optlen);
```
"""
function io_uring_prep_cmd_sock(sqe, cmd_op, fd, level, optname, optval, optlen)
    @ccall liburing.io_uring_prep_cmd_sock(sqe::Ptr{io_uring_sqe}, cmd_op::Cint, fd::Cint, level::Cint, optname::Cint, optval::Ptr{Cvoid}, optlen::Cint)::Cvoid
end

"""
    io_uring_prep_waitid(sqe, idtype, id, infop, options, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_waitid(struct io_uring_sqe *sqe, idtype_t idtype, id_t id, siginfo_t *infop, int options, unsigned int flags);
```
"""
function io_uring_prep_waitid(sqe, idtype, id, infop, options, flags)
    @ccall liburing.io_uring_prep_waitid(sqe::Ptr{io_uring_sqe}, idtype::idtype_t, id::id_t, infop::Ptr{siginfo_t}, options::Cint, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_futex_wake(sqe, futex, val, mask, futex_flags, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_futex_wake(struct io_uring_sqe *sqe, uint32_t *futex, uint64_t val, uint64_t mask, uint32_t futex_flags, unsigned int flags);
```
"""
function io_uring_prep_futex_wake(sqe, futex, val, mask, futex_flags, flags)
    @ccall liburing.io_uring_prep_futex_wake(sqe::Ptr{io_uring_sqe}, futex::Ptr{UInt32}, val::UInt64, mask::UInt64, futex_flags::UInt32, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_futex_wait(sqe, futex, val, mask, futex_flags, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_futex_wait(struct io_uring_sqe *sqe, uint32_t *futex, uint64_t val, uint64_t mask, uint32_t futex_flags, unsigned int flags);
```
"""
function io_uring_prep_futex_wait(sqe, futex, val, mask, futex_flags, flags)
    @ccall liburing.io_uring_prep_futex_wait(sqe::Ptr{io_uring_sqe}, futex::Ptr{UInt32}, val::UInt64, mask::UInt64, futex_flags::UInt32, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_futex_waitv(sqe, futex, nr_futex, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_futex_waitv(struct io_uring_sqe *sqe, struct futex_waitv *futex, uint32_t nr_futex, unsigned int flags);
```
"""
function io_uring_prep_futex_waitv(sqe, futex, nr_futex, flags)
    @ccall liburing.io_uring_prep_futex_waitv(sqe::Ptr{io_uring_sqe}, futex::Ptr{futex_waitv}, nr_futex::UInt32, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_fixed_fd_install(sqe, fd, flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_fixed_fd_install(struct io_uring_sqe *sqe, int fd, unsigned int flags);
```
"""
function io_uring_prep_fixed_fd_install(sqe, fd, flags)
    @ccall liburing.io_uring_prep_fixed_fd_install(sqe::Ptr{io_uring_sqe}, fd::Cint, flags::Cuint)::Cvoid
end

"""
    io_uring_prep_cmd_discard(sqe, fd, offset, nbytes)

### Prototype
```c
IOURINGINLINE void io_uring_prep_cmd_discard(struct io_uring_sqe *sqe, int fd, uint64_t offset, uint64_t nbytes);
```
"""
function io_uring_prep_cmd_discard(sqe, fd, offset, nbytes)
    @ccall liburing.io_uring_prep_cmd_discard(sqe::Ptr{io_uring_sqe}, fd::Cint, offset::UInt64, nbytes::UInt64)::Cvoid
end

"""
    io_uring_prep_pipe(sqe, fds, pipe_flags)

### Prototype
```c
IOURINGINLINE void io_uring_prep_pipe(struct io_uring_sqe *sqe, int *fds, int pipe_flags);
```
"""
function io_uring_prep_pipe(sqe, fds, pipe_flags)
    @ccall liburing.io_uring_prep_pipe(sqe::Ptr{io_uring_sqe}, fds::Ptr{Cint}, pipe_flags::Cint)::Cvoid
end

"""
    io_uring_prep_pipe_direct(sqe, fds, pipe_flags, file_index)

### Prototype
```c
IOURINGINLINE void io_uring_prep_pipe_direct(struct io_uring_sqe *sqe, int *fds, int pipe_flags, unsigned int file_index);
```
"""
function io_uring_prep_pipe_direct(sqe, fds, pipe_flags, file_index)
    @ccall liburing.io_uring_prep_pipe_direct(sqe::Ptr{io_uring_sqe}, fds::Ptr{Cint}, pipe_flags::Cint, file_index::Cuint)::Cvoid
end

"""
    io_uring_load_sq_head(ring)

### Prototype
```c
IOURINGINLINE unsigned io_uring_load_sq_head(const struct io_uring *ring);
```
"""
function io_uring_load_sq_head(ring)
    @ccall liburing.io_uring_load_sq_head(ring::Ptr{io_uring})::Cuint
end

"""
    io_uring_sq_ready(ring)

### Prototype
```c
IOURINGINLINE unsigned io_uring_sq_ready(const struct io_uring *ring);
```
"""
function io_uring_sq_ready(ring)
    @ccall liburing.io_uring_sq_ready(ring::Ptr{io_uring})::Cuint
end

"""
    io_uring_sq_space_left(ring)

### Prototype
```c
IOURINGINLINE unsigned io_uring_sq_space_left(const struct io_uring *ring);
```
"""
function io_uring_sq_space_left(ring)
    @ccall liburing.io_uring_sq_space_left(ring::Ptr{io_uring})::Cuint
end

"""
    io_uring_sqe_shift_from_flags(flags)

### Prototype
```c
IOURINGINLINE unsigned io_uring_sqe_shift_from_flags(unsigned flags);
```
"""
function io_uring_sqe_shift_from_flags(flags)
    @ccall liburing.io_uring_sqe_shift_from_flags(flags::Cuint)::Cuint
end

"""
    io_uring_sqe_shift(ring)

### Prototype
```c
IOURINGINLINE unsigned io_uring_sqe_shift(const struct io_uring *ring);
```
"""
function io_uring_sqe_shift(ring)
    @ccall liburing.io_uring_sqe_shift(ring::Ptr{io_uring})::Cuint
end

"""
    io_uring_sqring_wait(ring)

### Prototype
```c
IOURINGINLINE int io_uring_sqring_wait(struct io_uring *ring);
```
"""
function io_uring_sqring_wait(ring)
    @ccall liburing.io_uring_sqring_wait(ring::Ptr{io_uring})::Cint
end

"""
    io_uring_cq_ready(ring)

### Prototype
```c
IOURINGINLINE unsigned io_uring_cq_ready(const struct io_uring *ring);
```
"""
function io_uring_cq_ready(ring)
    @ccall liburing.io_uring_cq_ready(ring::Ptr{io_uring})::Cuint
end

"""
    io_uring_cq_has_overflow(ring)

### Prototype
```c
IOURINGINLINE bool io_uring_cq_has_overflow(const struct io_uring *ring);
```
"""
function io_uring_cq_has_overflow(ring)
    @ccall liburing.io_uring_cq_has_overflow(ring::Ptr{io_uring})::Bool
end

"""
    io_uring_cq_eventfd_enabled(ring)

### Prototype
```c
IOURINGINLINE bool io_uring_cq_eventfd_enabled(const struct io_uring *ring);
```
"""
function io_uring_cq_eventfd_enabled(ring)
    @ccall liburing.io_uring_cq_eventfd_enabled(ring::Ptr{io_uring})::Bool
end

"""
    io_uring_cq_eventfd_toggle(ring, enabled)

### Prototype
```c
IOURINGINLINE int io_uring_cq_eventfd_toggle(struct io_uring *ring, bool enabled);
```
"""
function io_uring_cq_eventfd_toggle(ring, enabled)
    @ccall liburing.io_uring_cq_eventfd_toggle(ring::Ptr{io_uring}, enabled::Bool)::Cint
end

"""
    io_uring_wait_cqe_nr(ring, cqe_ptr, wait_nr)

### Prototype
```c
IOURINGINLINE int io_uring_wait_cqe_nr(struct io_uring *ring, struct io_uring_cqe **cqe_ptr, unsigned wait_nr);
```
"""
function io_uring_wait_cqe_nr(ring, cqe_ptr, wait_nr)
    @ccall liburing.io_uring_wait_cqe_nr(ring::Ptr{io_uring}, cqe_ptr::Ptr{Ptr{io_uring_cqe}}, wait_nr::Cuint)::Cint
end

"""
    __io_uring_peek_cqe(ring, cqe_ptr, nr_available)

### Prototype
```c
static inline int __io_uring_peek_cqe(struct io_uring *ring, struct io_uring_cqe **cqe_ptr, unsigned *nr_available);
```
"""
function __io_uring_peek_cqe(ring, cqe_ptr, nr_available)
    @ccall liburing.__io_uring_peek_cqe(ring::Ptr{io_uring}, cqe_ptr::Ptr{Ptr{io_uring_cqe}}, nr_available::Ptr{Cuint})::Cint
end

"""
    io_uring_peek_cqe(ring, cqe_ptr)

### Prototype
```c
IOURINGINLINE int io_uring_peek_cqe(struct io_uring *ring, struct io_uring_cqe **cqe_ptr);
```
"""
function io_uring_peek_cqe(ring, cqe_ptr)
    @ccall liburing.io_uring_peek_cqe(ring::Ptr{io_uring}, cqe_ptr::Ptr{Ptr{io_uring_cqe}})::Cint
end

"""
    io_uring_wait_cqe(ring, cqe_ptr)

### Prototype
```c
IOURINGINLINE int io_uring_wait_cqe(struct io_uring *ring, struct io_uring_cqe **cqe_ptr);
```
"""
function io_uring_wait_cqe(ring, cqe_ptr)
    @ccall liburing.io_uring_wait_cqe(ring::Ptr{io_uring}, cqe_ptr::Ptr{Ptr{io_uring_cqe}})::Cint
end

"""
    _io_uring_get_sqe(ring)

### Prototype
```c
IOURINGINLINE struct io_uring_sqe *_io_uring_get_sqe(struct io_uring *ring);
```
"""
function _io_uring_get_sqe(ring)
    @ccall liburing._io_uring_get_sqe(ring::Ptr{io_uring})::Ptr{io_uring_sqe}
end

"""
    io_uring_buf_ring_mask(ring_entries)

### Prototype
```c
IOURINGINLINE int io_uring_buf_ring_mask(__u32 ring_entries);
```
"""
function io_uring_buf_ring_mask(ring_entries)
    @ccall liburing.io_uring_buf_ring_mask(ring_entries::__u32)::Cint
end

"""
    io_uring_buf_ring_init(br)

### Prototype
```c
IOURINGINLINE void io_uring_buf_ring_init(struct io_uring_buf_ring *br);
```
"""
function io_uring_buf_ring_init(br)
    @ccall liburing.io_uring_buf_ring_init(br::Ptr{io_uring_buf_ring})::Cvoid
end

"""
    io_uring_buf_ring_add(br, addr, len, bid, mask, buf_offset)

### Prototype
```c
IOURINGINLINE void io_uring_buf_ring_add(struct io_uring_buf_ring *br, void *addr, unsigned int len, unsigned short bid, int mask, int buf_offset);
```
"""
function io_uring_buf_ring_add(br, addr, len, bid, mask, buf_offset)
    @ccall liburing.io_uring_buf_ring_add(br::Ptr{io_uring_buf_ring}, addr::Ptr{Cvoid}, len::Cuint, bid::Cushort, mask::Cint, buf_offset::Cint)::Cvoid
end

"""
    io_uring_buf_ring_advance(br, count)

### Prototype
```c
IOURINGINLINE void io_uring_buf_ring_advance(struct io_uring_buf_ring *br, int count);
```
"""
function io_uring_buf_ring_advance(br, count)
    @ccall liburing.io_uring_buf_ring_advance(br::Ptr{io_uring_buf_ring}, count::Cint)::Cvoid
end

"""
    __io_uring_buf_ring_cq_advance(ring, br, cq_count, buf_count)

### Prototype
```c
IOURINGINLINE void __io_uring_buf_ring_cq_advance(struct io_uring *ring, struct io_uring_buf_ring *br, int cq_count, int buf_count);
```
"""
function __io_uring_buf_ring_cq_advance(ring, br, cq_count, buf_count)
    @ccall liburing.__io_uring_buf_ring_cq_advance(ring::Ptr{io_uring}, br::Ptr{io_uring_buf_ring}, cq_count::Cint, buf_count::Cint)::Cvoid
end

"""
    io_uring_buf_ring_cq_advance(ring, br, count)

### Prototype
```c
IOURINGINLINE void io_uring_buf_ring_cq_advance(struct io_uring *ring, struct io_uring_buf_ring *br, int count);
```
"""
function io_uring_buf_ring_cq_advance(ring, br, count)
    @ccall liburing.io_uring_buf_ring_cq_advance(ring::Ptr{io_uring}, br::Ptr{io_uring_buf_ring}, count::Cint)::Cvoid
end

"""
    io_uring_buf_ring_available(ring, br, bgid)

### Prototype
```c
IOURINGINLINE int io_uring_buf_ring_available(struct io_uring *ring, struct io_uring_buf_ring *br, unsigned short bgid);
```
"""
function io_uring_buf_ring_available(ring, br, bgid)
    @ccall liburing.io_uring_buf_ring_available(ring::Ptr{io_uring}, br::Ptr{io_uring_buf_ring}, bgid::Cushort)::Cint
end

"""
    io_uring_get_sqe(ring)

### Prototype
```c
IOURINGINLINE struct io_uring_sqe *io_uring_get_sqe(struct io_uring *ring);
```
"""
function io_uring_get_sqe(ring)
    @ccall liburing.io_uring_get_sqe(ring::Ptr{io_uring})::Ptr{io_uring_sqe}
end

"""
    io_uring_mlock_size(entries, flags)

### Prototype
```c
ssize_t io_uring_mlock_size(unsigned entries, unsigned flags);
```
"""
function io_uring_mlock_size(entries, flags)
    @ccall liburing.io_uring_mlock_size(entries::Cuint, flags::Cuint)::Cssize_t
end

"""
    io_uring_mlock_size_params(entries, p)

### Prototype
```c
ssize_t io_uring_mlock_size_params(unsigned entries, struct io_uring_params *p);
```
"""
function io_uring_mlock_size_params(entries, p)
    @ccall liburing.io_uring_mlock_size_params(entries::Cuint, p::Ptr{io_uring_params})::Cssize_t
end

"""
    io_uring_memory_size(entries, flags)

### Prototype
```c
ssize_t io_uring_memory_size(unsigned entries, unsigned flags);
```
"""
function io_uring_memory_size(entries, flags)
    @ccall liburing.io_uring_memory_size(entries::Cuint, flags::Cuint)::Cssize_t
end

"""
    io_uring_memory_size_params(entries, p)

### Prototype
```c
ssize_t io_uring_memory_size_params(unsigned entries, struct io_uring_params *p);
```
"""
function io_uring_memory_size_params(entries, p)
    @ccall liburing.io_uring_memory_size_params(entries::Cuint, p::Ptr{io_uring_params})::Cssize_t
end

"""
    io_uring_major_version()

### Prototype
```c
int io_uring_major_version(void);
```
"""
function io_uring_major_version()
    @ccall liburing.io_uring_major_version()::Cint
end

"""
    io_uring_minor_version()

### Prototype
```c
int io_uring_minor_version(void);
```
"""
function io_uring_minor_version()
    @ccall liburing.io_uring_minor_version()::Cint
end

"""
    io_uring_check_version(major, minor)

### Prototype
```c
bool io_uring_check_version(int major, int minor);
```
"""
function io_uring_check_version(major, minor)
    @ccall liburing.io_uring_check_version(major::Cint, minor::Cint)::Bool
end

struct __JL_Ctag_19
    si_pid::__pid_t
    si_uid::__uid_t
end
function Base.getproperty(x::Ptr{__JL_Ctag_19}, f::Symbol)
    f === :si_pid && return Ptr{__pid_t}(x + 0)
    f === :si_uid && return Ptr{__uid_t}(x + 4)
    return getfield(x, f)
end

function Base.getproperty(x::__JL_Ctag_19, f::Symbol)
    r = Ref{__JL_Ctag_19}(x)
    ptr = Base.unsafe_convert(Ptr{__JL_Ctag_19}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{__JL_Ctag_19}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end


struct __JL_Ctag_20
    si_tid::Cint
    si_overrun::Cint
    si_sigval::sigval_t
end
function Base.getproperty(x::Ptr{__JL_Ctag_20}, f::Symbol)
    f === :si_tid && return Ptr{Cint}(x + 0)
    f === :si_overrun && return Ptr{Cint}(x + 4)
    f === :si_sigval && return Ptr{sigval_t}(x + 8)
    return getfield(x, f)
end

function Base.getproperty(x::__JL_Ctag_20, f::Symbol)
    r = Ref{__JL_Ctag_20}(x)
    ptr = Base.unsafe_convert(Ptr{__JL_Ctag_20}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{__JL_Ctag_20}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end


struct __JL_Ctag_21
    si_pid::__pid_t
    si_uid::__uid_t
    si_sigval::sigval_t
end
function Base.getproperty(x::Ptr{__JL_Ctag_21}, f::Symbol)
    f === :si_pid && return Ptr{__pid_t}(x + 0)
    f === :si_uid && return Ptr{__uid_t}(x + 4)
    f === :si_sigval && return Ptr{sigval_t}(x + 8)
    return getfield(x, f)
end

function Base.getproperty(x::__JL_Ctag_21, f::Symbol)
    r = Ref{__JL_Ctag_21}(x)
    ptr = Base.unsafe_convert(Ptr{__JL_Ctag_21}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{__JL_Ctag_21}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end


struct __JL_Ctag_22
    si_pid::__pid_t
    si_uid::__uid_t
    si_status::Cint
    si_utime::__clock_t
    si_stime::__clock_t
end
function Base.getproperty(x::Ptr{__JL_Ctag_22}, f::Symbol)
    f === :si_pid && return Ptr{__pid_t}(x + 0)
    f === :si_uid && return Ptr{__uid_t}(x + 4)
    f === :si_status && return Ptr{Cint}(x + 8)
    f === :si_utime && return Ptr{__clock_t}(x + 16)
    f === :si_stime && return Ptr{__clock_t}(x + 24)
    return getfield(x, f)
end

function Base.getproperty(x::__JL_Ctag_22, f::Symbol)
    r = Ref{__JL_Ctag_22}(x)
    ptr = Base.unsafe_convert(Ptr{__JL_Ctag_22}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{__JL_Ctag_22}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end


struct __JL_Ctag_23
    si_addr::Ptr{Cvoid}
end
function Base.getproperty(x::Ptr{__JL_Ctag_23}, f::Symbol)
    f === :si_addr && return Ptr{Ptr{Cvoid}}(x + 0)
    return getfield(x, f)
end

function Base.getproperty(x::__JL_Ctag_23, f::Symbol)
    r = Ref{__JL_Ctag_23}(x)
    ptr = Base.unsafe_convert(Ptr{__JL_Ctag_23}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{__JL_Ctag_23}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end


struct __JL_Ctag_24
    si_band::Clong
    si_fd::Cint
end
function Base.getproperty(x::Ptr{__JL_Ctag_24}, f::Symbol)
    f === :si_band && return Ptr{Clong}(x + 0)
    f === :si_fd && return Ptr{Cint}(x + 8)
    return getfield(x, f)
end

function Base.getproperty(x::__JL_Ctag_24, f::Symbol)
    r = Ref{__JL_Ctag_24}(x)
    ptr = Base.unsafe_convert(Ptr{__JL_Ctag_24}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{__JL_Ctag_24}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end


const FUTEX_32 = 2

const FUTEX_WAITV_MAX = 128

const BLOCK_URING_CMD_DISCARD = _IO(0x12, 0)

const IORING_FILE_INDEX_ALLOC = ~(Cuint(0))

const IOSQE_FIXED_FILE = Cuint(1) << IOSQE_FIXED_FILE_BIT

const IOSQE_IO_DRAIN = Cuint(1) << IOSQE_IO_DRAIN_BIT

const IOSQE_IO_LINK = Cuint(1) << IOSQE_IO_LINK_BIT

const IOSQE_IO_HARDLINK = Cuint(1) << IOSQE_IO_HARDLINK_BIT

const IOSQE_ASYNC = Cuint(1) << IOSQE_ASYNC_BIT

const IOSQE_BUFFER_SELECT = Cuint(1) << IOSQE_BUFFER_SELECT_BIT

const IOSQE_CQE_SKIP_SUCCESS = Cuint(1) << IOSQE_CQE_SKIP_SUCCESS_BIT

const IORING_SETUP_IOPOLL = Cuint(1) << 0

const IORING_SETUP_SQPOLL = Cuint(1) << 1

const IORING_SETUP_SQ_AFF = Cuint(1) << 2

const IORING_SETUP_CQSIZE = Cuint(1) << 3

const IORING_SETUP_CLAMP = Cuint(1) << 4

const IORING_SETUP_ATTACH_WQ = Cuint(1) << 5

const IORING_SETUP_R_DISABLED = Cuint(1) << 6

const IORING_SETUP_SUBMIT_ALL = Cuint(1) << 7

const IORING_SETUP_COOP_TASKRUN = Cuint(1) << 8

const IORING_SETUP_TASKRUN_FLAG = Cuint(1) << 9

const IORING_SETUP_SQE128 = Cuint(1) << 10

const IORING_SETUP_CQE32 = Cuint(1) << 11

const IORING_SETUP_SINGLE_ISSUER = Cuint(1) << 12

const IORING_SETUP_DEFER_TASKRUN = Cuint(1) << 13

const IORING_SETUP_NO_MMAP = Cuint(1) << 14

const IORING_SETUP_REGISTERED_FD_ONLY = Cuint(1) << 15

const IORING_SETUP_NO_SQARRAY = Cuint(1) << 16

const IORING_SETUP_HYBRID_IOPOLL = Cuint(1) << 17

const IORING_URING_CMD_FIXED = Cuint(1) << 0

const IORING_URING_CMD_MASK = IORING_URING_CMD_FIXED

const IORING_FSYNC_DATASYNC = Cuint(1) << 0

const IORING_TIMEOUT_ABS = Cuint(1) << 0

const IORING_TIMEOUT_UPDATE = Cuint(1) << 1

const IORING_TIMEOUT_BOOTTIME = Cuint(1) << 2

const IORING_TIMEOUT_REALTIME = Cuint(1) << 3

const IORING_LINK_TIMEOUT_UPDATE = Cuint(1) << 4

const IORING_TIMEOUT_ETIME_SUCCESS = Cuint(1) << 5

const IORING_TIMEOUT_MULTISHOT = Cuint(1) << 6

const IORING_TIMEOUT_CLOCK_MASK = IORING_TIMEOUT_BOOTTIME | IORING_TIMEOUT_REALTIME

const IORING_TIMEOUT_UPDATE_MASK = IORING_TIMEOUT_UPDATE | IORING_LINK_TIMEOUT_UPDATE

const SPLICE_F_FD_IN_FIXED = Cuint(1) << 31

const IORING_POLL_ADD_MULTI = Cuint(1) << 0

const IORING_POLL_UPDATE_EVENTS = Cuint(1) << 1

const IORING_POLL_UPDATE_USER_DATA = Cuint(1) << 2

const IORING_POLL_ADD_LEVEL = Cuint(1) << 3

const IORING_ASYNC_CANCEL_ALL = Cuint(1) << 0

const IORING_ASYNC_CANCEL_FD = Cuint(1) << 1

const IORING_ASYNC_CANCEL_ANY = Cuint(1) << 2

const IORING_ASYNC_CANCEL_FD_FIXED = Cuint(1) << 3

const IORING_ASYNC_CANCEL_USERDATA = Cuint(1) << 4

const IORING_ASYNC_CANCEL_OP = Cuint(1) << 5

const IORING_RECVSEND_POLL_FIRST = Cuint(1) << 0

const IORING_RECV_MULTISHOT = Cuint(1) << 1

const IORING_RECVSEND_FIXED_BUF = Cuint(1) << 2

const IORING_SEND_ZC_REPORT_USAGE = Cuint(1) << 3

const IORING_RECVSEND_BUNDLE = Cuint(1) << 4

const IORING_SEND_VECTORIZED = Cuint(1) << 5

const IORING_NOTIF_USAGE_ZC_COPIED = Cuint(1) << 31

const IORING_ACCEPT_MULTISHOT = Cuint(1) << 0

const IORING_ACCEPT_DONTWAIT = Cuint(1) << 1

const IORING_ACCEPT_POLL_FIRST = Cuint(1) << 2

const IORING_MSG_RING_CQE_SKIP = Cuint(1) << 0

const IORING_MSG_RING_FLAGS_PASS = Cuint(1) << 1

const IORING_FIXED_FD_NO_CLOEXEC = Cuint(1) << 0

const IORING_NOP_INJECT_RESULT = Cuint(1) << 0

const IORING_CQE_F_BUFFER = Cuint(1) << 0

const IORING_CQE_F_MORE = Cuint(1) << 1

const IORING_CQE_F_SOCK_NONEMPTY = Cuint(1) << 2

const IORING_CQE_F_NOTIF = Cuint(1) << 3

const IORING_CQE_F_BUF_MORE = Cuint(1) << 4

const IORING_CQE_BUFFER_SHIFT = 16

const IORING_OFF_SQ_RING = Culonglong(0)

const IORING_OFF_CQ_RING = Culonglong(0x08000000)

const IORING_OFF_SQES = Culonglong(0x10000000)

const IORING_OFF_PBUF_RING = Culonglong(0x80000000)

const IORING_OFF_PBUF_SHIFT = 16

const IORING_OFF_MMAP_MASK = Culonglong(0xf8000000)

const IORING_SQ_NEED_WAKEUP = Cuint(1) << 0

const IORING_SQ_CQ_OVERFLOW = Cuint(1) << 1

const IORING_SQ_TASKRUN = Cuint(1) << 2

const IORING_CQ_EVENTFD_DISABLED = Cuint(1) << 0

const IORING_ENTER_GETEVENTS = Cuint(1) << 0

const IORING_ENTER_SQ_WAKEUP = Cuint(1) << 1

const IORING_ENTER_SQ_WAIT = Cuint(1) << 2

const IORING_ENTER_EXT_ARG = Cuint(1) << 3

const IORING_ENTER_REGISTERED_RING = Cuint(1) << 4

const IORING_ENTER_ABS_TIMER = Cuint(1) << 5

const IORING_ENTER_EXT_ARG_REG = Cuint(1) << 6

const IORING_ENTER_NO_IOWAIT = Cuint(1) << 7

const IORING_FEAT_SINGLE_MMAP = Cuint(1) << 0

const IORING_FEAT_NODROP = Cuint(1) << 1

const IORING_FEAT_SUBMIT_STABLE = Cuint(1) << 2

const IORING_FEAT_RW_CUR_POS = Cuint(1) << 3

const IORING_FEAT_CUR_PERSONALITY = Cuint(1) << 4

const IORING_FEAT_FAST_POLL = Cuint(1) << 5

const IORING_FEAT_POLL_32BITS = Cuint(1) << 6

const IORING_FEAT_SQPOLL_NONFIXED = Cuint(1) << 7

const IORING_FEAT_EXT_ARG = Cuint(1) << 8

const IORING_FEAT_NATIVE_WORKERS = Cuint(1) << 9

const IORING_FEAT_RSRC_TAGS = Cuint(1) << 10

const IORING_FEAT_CQE_SKIP = Cuint(1) << 11

const IORING_FEAT_LINKED_FILE = Cuint(1) << 12

const IORING_FEAT_REG_REG_RING = Cuint(1) << 13

const IORING_FEAT_RECVSEND_BUNDLE = Cuint(1) << 14

const IORING_FEAT_MIN_TIMEOUT = Cuint(1) << 15

const IORING_FEAT_RW_ATTR = Cuint(1) << 16

const IORING_FEAT_NO_IOWAIT = Cuint(1) << 17

const IORING_RSRC_REGISTER_SPARSE = Cuint(1) << 0

const IORING_REGISTER_FILES_SKIP = -2

const IO_URING_OP_SUPPORTED = Cuint(1) << 0

const IORING_TIMESTAMP_HW_SHIFT = 16

const IORING_TIMESTAMP_TYPE_SHIFT = IORING_TIMESTAMP_HW_SHIFT + 1

const IORING_CQE_F_TSTAMP_HW = __u32(1) << IORING_TIMESTAMP_HW_SHIFT

const IORING_ZCRX_AREA_SHIFT = 48

const IO_URING_VERSION_MAJOR = 2

const IO_URING_VERSION_MINOR = 12

# Skipping MacroDefinition: IOURINGINLINE static inline

const __NR_io_uring_setup = 425

const __NR_io_uring_enter = 426

const __NR_io_uring_register = 427

# exports
const PREFIXES = ["io_uring_", "IORING_"]
for name in names(@__MODULE__; all=true), prefix in PREFIXES
    if startswith(string(name), prefix)
        @eval export $name
    end
end

end # module
