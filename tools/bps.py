#!/usr/bin/env python3
"""Minimal BPS patch tool (no dependencies).

  python3 tools/bps.py create <source> <target> <patch.bps>
  python3 tools/bps.py apply  <source> <patch.bps> <output>

'create' writes a linear patch: SourceRead where bytes are unchanged,
TargetRead for new bytes, and TargetCopy to compress runs of one byte.
It is not as small as Flips' output but any BPS patcher can apply it.
"""
import sys
import zlib

SOURCE_READ, TARGET_READ, SOURCE_COPY, TARGET_COPY = range(4)
MIN_RUN = 8  # runs of one repeated byte at least this long use TargetCopy


def enc_num(n):
    out = bytearray()
    while True:
        x = n & 0x7F
        n >>= 7
        if n == 0:
            out.append(0x80 | x)
            return bytes(out)
        out.append(x)
        n -= 1


def enc_signed(n):
    return enc_num((abs(n) << 1) | (1 if n < 0 else 0))


def crc(data):
    return (zlib.crc32(data) & 0xFFFFFFFF).to_bytes(4, "little")


def create(src, tgt):
    out = bytearray(b"BPS1")
    out += enc_num(len(src)) + enc_num(len(tgt)) + enc_num(0)
    target_rel = 0
    pending = bytearray()  # bytes waiting to go out as one TargetRead

    def flush_pending():
        if pending:
            out.extend(enc_num(((len(pending) - 1) << 2) | TARGET_READ))
            out.extend(pending)
            pending.clear()

    i, n = 0, len(tgt)
    while i < n:
        # Unchanged bytes at the same offset: SourceRead.
        j = i
        while j < n and j < len(src) and src[j] == tgt[j]:
            j += 1
        if j - i >= 4 or (j > i and j == n):
            flush_pending()
            out += enc_num(((j - i - 1) << 2) | SOURCE_READ)
            i = j
            continue
        # A run of one repeated byte: write it once, then TargetCopy the rest.
        j = i + 1
        while j < n and tgt[j] == tgt[i]:
            j += 1
        if j - i >= MIN_RUN:
            pending.append(tgt[i])
            flush_pending()
            length = j - i - 1
            out += enc_num(((length - 1) << 2) | TARGET_COPY)
            out += enc_signed(i - target_rel)
            target_rel = i + length
            i = j
            continue
        pending.append(tgt[i])
        i += 1
    flush_pending()
    out += crc(src) + crc(tgt)
    out += crc(bytes(out))
    return bytes(out)


def dec_num(p, pos):
    data, shift = 0, 1
    while True:
        x = p[pos]
        pos += 1
        data += (x & 0x7F) * shift
        if x & 0x80:
            return data, pos
        shift <<= 7
        data += shift


def apply(src, patch):
    if patch[:4] != b"BPS1":
        raise ValueError("not a BPS patch")
    if crc(patch[:-4]) != patch[-4:]:
        raise ValueError("patch checksum mismatch")
    if crc(src) != patch[-12:-8]:
        raise ValueError("source file does not match this patch")
    pos = 4
    src_size, pos = dec_num(patch, pos)
    tgt_size, pos = dec_num(patch, pos)
    meta_size, pos = dec_num(patch, pos)
    pos += meta_size
    if src_size != len(src):
        raise ValueError("source size mismatch")
    out = bytearray()
    src_rel = tgt_rel = 0
    end = len(patch) - 12
    while pos < end:
        data, pos = dec_num(patch, pos)
        action, length = data & 3, (data >> 2) + 1
        if action == SOURCE_READ:
            out += src[len(out):len(out) + length]
        elif action == TARGET_READ:
            out += patch[pos:pos + length]
            pos += length
        else:
            off, pos = dec_num(patch, pos)
            off = -(off >> 1) if off & 1 else off >> 1
            if action == SOURCE_COPY:
                src_rel += off
                out += src[src_rel:src_rel + length]
                src_rel += length
            else:
                tgt_rel += off
                for _ in range(length):  # may overlap, so byte by byte
                    out.append(out[tgt_rel])
                    tgt_rel += 1
    if len(out) != tgt_size or crc(bytes(out)) != patch[-8:-4]:
        raise ValueError("output checksum mismatch")
    return bytes(out)


def main(argv):
    if len(argv) != 5 or argv[1] not in ("create", "apply"):
        sys.exit(__doc__)
    a = open(argv[2], "rb").read()
    b = open(argv[3], "rb").read()
    if argv[1] == "create":
        patch = create(a, b)
        if apply(a, patch) != b:  # never write a patch that doesn't round-trip
            sys.exit("internal error: patch does not reproduce target")
        result = patch
    else:
        result = apply(a, b)
    open(argv[4], "wb").write(result)
    print(f"Wrote {argv[4]} ({len(result)} bytes)")


if __name__ == "__main__":
    main(sys.argv)
