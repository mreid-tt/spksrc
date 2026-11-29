#!/usr/bin/env python3

import os
import re
import struct
import subprocess
import sys

MAX_VERSION = (2, 26)
ALLOWED_HIGH_SYMBOLS = {
    "libclrjit.so": frozenset({"expf", "logf", "log2f", "powf"}),
    "libcoreclr.so": frozenset({"expf", "logf", "log2f", "powf", "memfd_create"}),
    "libclrgcexp.so": frozenset({"logf"}),
    "libMono.Unix.so": frozenset({"lstat", "mknodat", "stat", "mknod", "fstat", "fstatat"}),
}
SYMBOL_VERSION_RE = re.compile(r"\bUND\s+(\S+?)@(GLIBC_[0-9.]+)")


def version_key(version):
    return tuple(int(part) for part in version.split("_", 1)[1].split("."))


def check(path):
    result = subprocess.run(
        ["readelf", "--dyn-syms", "--wide", path],
        capture_output=True,
        text=True,
    )
    if result.returncode != 0:
        return

    allowed = ALLOWED_HIGH_SYMBOLS.get(os.path.basename(path), frozenset())
    unexpected = set()
    for line in result.stdout.splitlines():
        match = SYMBOL_VERSION_RE.search(line)
        if match and version_key(match.group(2)) > MAX_VERSION and match.group(1) not in allowed:
            unexpected.add("%s@%s" % (match.group(1), match.group(2)))

    if unexpected:
        raise SystemExit(
            "%s: unsupported GLIBC requirements: %s"
            % (path, ", ".join(sorted(unexpected)))
        )


def elf_hash(name):
    value = 0
    for byte in name:
        value = (value << 4) + byte
        high = value & 0xF0000000
        if high:
            value ^= high >> 24
        value &= ~high & 0xFFFFFFFF
    return value


def patch(path, old=b"GLIBC_2.27", new=b"GLIBC_2.26"):
    if len(old) != len(new):
        raise ValueError("version names must have equal length")

    data = bytearray(open(path, "rb").read())
    elf_class = data[4]
    endian = data[5]
    if endian != 1:
        raise ValueError("only little-endian ELF is supported")

    if elf_class == 2:
        shoff = struct.unpack_from("<Q", data, 0x28)[0]
        shentsize = struct.unpack_from("<H", data, 0x3A)[0]
        shnum = struct.unpack_from("<H", data, 0x3C)[0]
        sh_fmt = "<IIQQQQIIQQ"
        sh_size = 64
        sh_offset, sh_link = 4, 6
    elif elf_class == 1:
        shoff = struct.unpack_from("<I", data, 0x20)[0]
        shentsize = struct.unpack_from("<H", data, 0x2E)[0]
        shnum = struct.unpack_from("<H", data, 0x30)[0]
        sh_fmt = "<IIIIIIIIII"
        sh_size = 40
        sh_offset, sh_link = 4, 6
    else:
        raise ValueError("unsupported ELF class")

    sections = []
    for index in range(shnum):
        values = struct.unpack_from(sh_fmt, data, shoff + index * shentsize)
        sections.append(values)

    dynstr_index = None
    verneed_index = None
    for index, section in enumerate(sections):
        sh_type = section[1]
        if sh_type == 0x6FFFFFFE:
            verneed_index = index
            dynstr_index = section[sh_link]
            break
    if verneed_index is None:
        return

    verneed = sections[verneed_index]
    verneed_offset = verneed[sh_offset]
    verneed_size = verneed[5]
    dynstr = sections[dynstr_index]
    dynstr_offset = dynstr[sh_offset]
    dynstr_size = dynstr[5]
    dynstr_data = bytes(data[dynstr_offset:dynstr_offset + dynstr_size])

    position = 0
    while position < verneed_size:
        vn_version, vn_cnt, vn_file, vn_aux, vn_next = struct.unpack_from(
            "<HHIII", data, verneed_offset + position
        )
        aux_position = position + vn_aux
        for _ in range(vn_cnt):
            vna_hash, vna_flags, vna_other, vna_name, vna_next = struct.unpack_from(
                "<IHHII", data, verneed_offset + aux_position
            )
            name = dynstr_data[vna_name:dynstr_data.index(b"\0", vna_name)]
            if name == old:
                struct.pack_into("<I", data, verneed_offset + aux_position, elf_hash(new))
            aux_position += vna_next
        if vn_next == 0:
            break
        position += vn_next

    data = data.replace(old, new)
    open(path, "wb").write(data)


if __name__ == "__main__":
    args = sys.argv[1:]
    check_only = bool(args and args[0] == "--check")
    if check_only:
        args = args[1:]

    for filename in args:
        check(filename)
        if not check_only:
            patch(filename, b"GLIBC_2.27", b"GLIBC_2.26")
            patch(filename, b"GLIBC_2.33", b"GLIBC_2.26")
            check(filename)
