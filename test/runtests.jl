using Test
using Liburing

if !Sys.islinux()
    @info "Liburing tests skipped on non-Linux platforms."
else
    @testset "Ring lifecycle" begin
        ring = Ring(2)
        @test isopen(ring)
        @test try_wait_cqe!(ring) === nothing
        @test isempty(peek_cqes(ring))
        @test drain_cqes!(ring) == 0
        @test opcode_supported(ring, LiburingC.IORING_OP_NOP) isa Bool
        ensure_opcode_supported(ring, LiburingC.IORING_OP_NOP)
        @test !opcode_supported(ring, 10_000)
        @test_throws ArgumentError ensure_opcode_supported(ring, 10_000)
        close(ring)
        @test !isopen(ring)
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
        prep_poll_remove!(sqe_entry, 42)
        ts = Ref(kernel_timespec(0, 1))
        prep_timeout!(sqe_entry, ts; count=0, flags=0)
        prep_timeout_remove!(sqe_entry, 42; flags=0)
        prep_timeout_update!(sqe_entry, ts, 42; flags=0)
        prep_cancel!(sqe_entry, 42; flags=0)
        prep_cancel_fd!(sqe_entry, 0; flags=0)
        close(ring)
    end
end
