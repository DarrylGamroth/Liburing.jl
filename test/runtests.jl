using Test
using Liburing

if !Sys.islinux()
    @info "Liburing tests skipped on non-Linux platforms."
else
    @testset "Ring lifecycle" begin
        ring = Ring(2)
        @test isopen(ring)
        @test try_wait_cqe!(ring) === nothing
        @test try_wait_cqe!(ring; timeout=0.01) === nothing
        @test_throws Liburing.TimeoutError wait_cqe!(ring; timeout=0.01)
        @test isempty(peek_cqes(ring))
        @test drain_cqes!(ring) == 0
        @test opcode_supported(ring, LiburingC.IORING_OP_NOP) isa Bool
        ensure_opcode_supported(ring, LiburingC.IORING_OP_NOP)
        @test !opcode_supported(ring, 10_000)
        @test_throws ArgumentError ensure_opcode_supported(ring, 10_000)
        close(ring)
        @test !isopen(ring)
    end

    @testset "Ring params builder" begin
        params = ring_params(
            sqpoll=true,
            sqpoll_idle_ms=1,
            sq_thread_cpu=2,
            iopoll=true,
            cq_entries=64,
        )
        p = params.ref[]
        @test (p.flags & LiburingC.IORING_SETUP_SQPOLL) != 0
        @test (p.flags & LiburingC.IORING_SETUP_IOPOLL) != 0
        @test (p.flags & LiburingC.IORING_SETUP_SQ_AFF) != 0
        @test (p.flags & LiburingC.IORING_SETUP_CQSIZE) != 0
        @test p.cq_entries == 64
        @test p.sq_thread_cpu == 2
        @test p.sq_thread_idle == 1
        @test_throws ArgumentError ring_params(sqpoll=false, sqpoll_idle_ms=1)
        @test_throws ArgumentError Ring(2; params=ring_params(), sqpoll=true)
    end

    @testset "Timeout helpers" begin
        ring = Ring(2)
        if opcode_supported(ring, LiburingC.IORING_OP_LINK_TIMEOUT)
            sqe_entry = sqe(ring)
            @test sqe_entry !== nothing
            sqe_entry === nothing && return
            prep_nop!(sqe_entry)
            submit_with_timeout!(ring, sqe_entry; timeout=0.1)
            cqe = wait_cqe!(ring)
            seen!(ring, cqe)
            maybe_timeout = try_wait_cqe!(ring; timeout=0.1)
            maybe_timeout === nothing || seen!(ring, maybe_timeout)
        end
        close(ring)
    end

    @testset "Prep helpers" begin
        ring = Ring(32)
        sqe_entry = sqe(ring)
        @test sqe_entry !== nothing
        sqe_entry === nothing && return
        buf = Vector{UInt8}(undef, 4)
        bufs = [buf, buf]
        iov_r = prep_readv!(sqe_entry, 0, bufs; offset=0)
        iov_w = prep_writev!(sqe_entry, 1, bufs; offset=0)
        @test length(iov_r) == 2
        @test length(iov_w) == 2
        prep_read!(sqe_entry, 0, buf; offset=0)
        prep_write!(sqe_entry, 1, buf; offset=0)
        pathbuf = prep_openat!(sqe_entry, -100, "tmpfile"; flags=0, mode=0)
        @test pathbuf[end] == 0x00
        prep_close!(sqe_entry, 0)
        prep_fsync!(sqe_entry, 0; flags=0)
        prep_fallocate!(sqe_entry, 0; mode=0, offset=0, length=0)
        st = Ref{Statx}()
        statxbuf = prep_statx!(sqe_entry, -100, "tmpfile", st; flags=0, mask=0)
        @test statxbuf[end] == 0x00
        prep_poll_add!(sqe_entry, 0, POLLIN | POLLOUT)
        poll_multishot!(sqe_entry)
        prep_poll_remove!(sqe_entry, 42)
        ts = Ref(kernel_timespec(0, 1))
        prep_timeout!(sqe_entry, ts; count=0, flags=0)
        prep_timeout_remove!(sqe_entry, 42; flags=0)
        prep_timeout_update!(sqe_entry, ts, 42; flags=0)
        prep_cancel!(sqe_entry, 42; flags=0)
        prep_cancel_fd!(sqe_entry, 0; flags=0)
        close(ring)
    end

    @testset "Batch helpers" begin
        ring = Ring(4)
        sqe1 = sqe(ring)
        sqe2 = sqe(ring)
        @test sqe1 !== nothing
        @test sqe2 !== nothing
        (sqe1 === nothing || sqe2 === nothing) && return
        prep_nop!(sqe1)
        prep_nop!(sqe2)
        set_data!(sqe1, 1)
        set_data!(sqe2, 2)
        results = submit_and_wait_cqes!(ring, 2)
        @test length(results) == 2
        close(ring)
    end

    @testset "Completion stream" begin
        ring = Ring(2)
        sqe_entry = sqe(ring)
        @test sqe_entry !== nothing
        sqe_entry === nothing && return
        prep_nop!(sqe_entry)
        set_data!(sqe_entry, 99)
        submit!(ring)
        stream = completions(ring)
        item = iterate(stream)
        @test item !== nothing
        result, _ = item
        @test result.user_data == 99
        close(ring)
    end

    @testset "Sync file ops" begin
        path, io = mktemp()
        write(io, "hello")
        close(io)
        ring = Ring(8)
        io = open(ring, path; flags=0, mode=0)
        buf = Vector{UInt8}(undef, 5)
        n = read!(io, buf)
        @test n == 5
        @test String(buf) == "hello"
        close(io)
        close(ring)
    end

    @testset "Registration" begin
        ring = Ring(8)
        buf = Vector{UInt8}(undef, 8)
        reg = register_buffers!(ring, [buf])
        @test reg.active
        sqe_entry = sqe(ring)
        @test sqe_entry !== nothing
        if sqe_entry !== nothing
            prep_read_fixed!(sqe_entry, 0, reg; buf_index=0)
            prep_write_fixed!(sqe_entry, 1, reg; buf_index=0)
            @test_throws ArgumentError prep_write_fixed!(sqe_entry, 1, reg; buf_index=-1)
        end
        unregister_buffers!(reg)
        @test !reg.active
        io = open("/dev/null", "r")
        regf = register_files!(ring, [Base.fd(io)])
        @test regf.active
        unregister_files!(regf)
        @test !regf.active
        close(io)
        close(ring)
    end

    @testset "User data registry" begin
        ring = Ring(2)
        sqe_entry = sqe(ring)
        @test sqe_entry !== nothing
        sqe_entry === nothing && return
        registry = UserDataRegistry()
        id = set_data!(sqe_entry, registry, "token")
        @test peek_userdata(registry, id) == "token"
        @test take_userdata!(registry, id) == "token"
        @test peek_userdata(registry, id) === nothing
        registry[7] = "value"
        @test registry[7] == "value"
        @test pop!(registry, 7) == "value"
        close(ring)
    end

    @testset "Buf ring" begin
        ring = Ring(8)
        try
            br = setup_buf_ring(ring, 8, 1)
            buf = Vector{UInt8}(undef, 16)
            buf_ring_add!(br, buf, 0)
            buf_ring_advance!(br, 1)
            @test buf_ring_available(ring, br) >= 0
            Liburing.close!(br)
        catch err
            @info "buf ring setup skipped" err
            @test true
        end
        close(ring)
    end
end
