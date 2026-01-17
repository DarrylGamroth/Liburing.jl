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
