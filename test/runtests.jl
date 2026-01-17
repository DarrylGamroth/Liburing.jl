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
end
