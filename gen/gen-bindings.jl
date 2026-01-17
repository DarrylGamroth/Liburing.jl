using Clang.Generators

using Clang_jll
using Liburing_jll

cd(@__DIR__)

include_dir = joinpath(Liburing_jll.artifact_dir, "include")

# wrapper generator options
options = load_options(joinpath(@__DIR__, "generator.toml"))

args = get_default_args()
push!(args, "-I$include_dir")
clang_include_root = joinpath(Clang_jll.artifact_dir, "lib", "clang")
clang_versions = filter(name -> isdir(joinpath(clang_include_root, name)), readdir(clang_include_root))
if !isempty(clang_versions)
    clang_include_dir = joinpath(clang_include_root, sort(clang_versions)[end], "include")
    push!(args, "-isystem$clang_include_dir")
end

headers = [
    joinpath(include_dir, "liburing.h"),
]

# create context
ctx = create_context(headers, args, options)

# run generator
build!(ctx)

# Rename the function wrapper to avoid the struct constructor name collision.
output_rel = get(get(options, "general", Dict()), "output_file_path", "../src/LiburingC.jl")
output_path = normpath(joinpath(@__DIR__, output_rel))
contents = read(output_path, String)
updated = replace(contents, "    io_uring_clone_buffers(dst, src)\n" => "    io_uring_clone_buffers_c(dst, src)\n")
updated = replace(updated, "function io_uring_clone_buffers(dst, src)\n" => "function io_uring_clone_buffers_c(dst, src)\n")
if updated != contents
    write(output_path, updated)
end
