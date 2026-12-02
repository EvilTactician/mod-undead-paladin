#!/usr/bin/env python3
"""
mod-undead-paladin: the client patch (patch-enUS-6.MPQ by default).

The 3.3.5a client only offers Paladin for Undead on the character screen when CharBaseInfo.dbc
has the pair, and needs the same skill and spell rows as the server. This builds the four
client DBCs from your current ones:

- CharBaseInfo.dbc: adds Undead (5) + Paladin (2), after Undead + Warrior.
- CharStartOutfit.dbc: adds rows 368 (male) and 369 (female), the gear shown when creating one.
- SkillRaceClassInfo.dbc: row 886 (paladin One-Handed Swords) also covers Undead.
- SkillLineAbility.dbc: Seal of Corruption, Judgement of Corruption, Blood Corruption, Judgement
  of Blood and the Thalassian Warhorse and Charger also cover Undead.

These are the same rows as data/sql/db-world/zz_undead_paladin_character.sql.

A patch MPQ replaces whole files, so give it the copy of each DBC the client uses now: the one in
the highest-numbered patch that has it. SkillLineAbility.dbc in particular may already be changed
by another patch (patch-enUS-4.MPQ from mod-retail-professions): take that one, or its changes
are lost. If that patch is rebuilt later, rebuild this one from its new SkillLineAbility.dbc.

Rows are changed where they are or inserted in place; the files are never re-sorted. Running it
again on its own output changes nothing.

    python3 build_client_patch.py --dbc-dir DBC_FOLDER --out patch-enUS-6.MPQ
    python3 build_client_patch.py --dbc-dir DBC_FOLDER --dbc-out OUT_FOLDER   (no StormLib needed)

Packing needs StormLib (libstorm). Point STORMLIB at it if it isn't /usr/local/lib/libstorm.dylib.

Released under the MIT License.
"""

import argparse
import ctypes
import os
import struct
import sys
import shutil
import tempfile

RACE_UNDEAD, CLASS_PALADIN = 5, 2
UNDEAD_BIT = 1 << (RACE_UNDEAD - 1)  # 16

# Same rows as the server SQL.
OUTFIT_IDS = {0: 368, 1: 369}                         # sex -> CharStartOutfit ID
OUTFIT = [                                            # (item, display, inventory type)
    (45, 3265, 4),      # Squire's Shirt
    (43, 9938, 8),      # Squire's Boots
    (44, 9937, 7),      # Squire's Pants
    (2361, 8690, 17),   # Battleworn Hammer
    (6948, 6418, 0),    # Hearthstone
    (159, 18084, 0),    # Refreshing Spring Water
    (4604, 15852, 0),   # Forest Mushroom Cap
]
SKILL_RACE_CLASS = {886: 43}                          # ID -> SkillID (One-Handed Swords)
SKILL_LINE_ABILITY = {                                # ID -> Spell
    14784: 31898,   # Judgement of Blood
    18308: 53733,   # Judgement of Corruption
    18311: 53736,   # Seal of Corruption
    18314: 53742,   # Blood Corruption
    15252: 34767,   # Summon Thalassian Charger (Holy)
    15253: 34769,   # Summon Thalassian Warhorse (Holy)
    20090: 34767,   # Summon Thalassian Charger (Mounts)
    20092: 34769,   # Summon Thalassian Warhorse (Mounts)
}
STOCK_SLA_ROWS = 10219

FILES = ("CharBaseInfo.dbc", "CharStartOutfit.dbc", "SkillRaceClassInfo.dbc", "SkillLineAbility.dbc")


class Dbc:
    """A WDBC file as raw records, kept in its own row order."""

    def __init__(self, path, fields, size):
        with open(path, "rb") as f:
            data = f.read()
        magic, count, nfields, rsize, strsize = struct.unpack_from("<4s4I", data, 0)
        if magic != b"WDBC" or nfields != fields or rsize != size:
            sys.exit("%s: not the 3.3.5a file (%d fields of %d bytes, expected %d of %d)"
                     % (path, nfields, rsize, fields, size))
        self.fields, self.size = nfields, rsize
        self.rows = [bytearray(data[20 + i * rsize:20 + (i + 1) * rsize]) for i in range(count)]
        self.strings = data[20 + count * rsize:20 + count * rsize + strsize]

    def write(self, path):
        with open(path, "wb") as f:
            f.write(struct.pack("<4s4I", b"WDBC", len(self.rows), self.fields, self.size, len(self.strings)))
            for row in self.rows:
                f.write(row)
            f.write(self.strings)

    def u32(self, row, field):
        return struct.unpack_from("<I", row, field * 4)[0]

    def set_u32(self, row, field, value):
        struct.pack_into("<I", row, field * 4, value)

    def by_id(self, row_id):
        return next((r for r in self.rows if self.u32(r, 0) == row_id), None)


def char_base_info(path):
    dbc = Dbc(path, 2, 2)                                    # race, class (one byte each)
    pairs = [(r[0], r[1]) for r in dbc.rows]
    if (RACE_UNDEAD, CLASS_PALADIN) in pairs:
        return dbc, "already has Undead Paladin"
    at = max(i for i, p in enumerate(pairs) if p[0] == RACE_UNDEAD and p[1] < CLASS_PALADIN) + 1
    dbc.rows.insert(at, bytearray((RACE_UNDEAD, CLASS_PALADIN)))
    return dbc, "Undead Paladin added"


def char_start_outfit(path):
    dbc = Dbc(path, 77, 296)                                 # ID, 4 bytes, 24 items, 24 displays, 24 types
    for sex, row_id in OUTFIT_IDS.items():
        row = bytearray(296)
        struct.pack_into("<I4B", row, 0, row_id, RACE_UNDEAD, CLASS_PALADIN, sex, 0)
        for n, (item, display, inv) in enumerate(OUTFIT):
            struct.pack_into("<i", row, 8 + n * 4, item)
            struct.pack_into("<i", row, 8 + 96 + n * 4, display)
            struct.pack_into("<i", row, 8 + 192 + n * 4, inv)
        for n in range(len(OUTFIT), 24):
            struct.pack_into("<i", row, 8 + n * 4, -1)       # unused item slots are -1 in the client file
            struct.pack_into("<i", row, 8 + 96 + n * 4, -1)
            struct.pack_into("<i", row, 8 + 192 + n * 4, -1)
        for old in dbc.rows:
            if dbc.u32(old, 0) != row_id and old[4:7] == bytes((RACE_UNDEAD, CLASS_PALADIN, sex)):
                sys.exit("CharStartOutfit.dbc: row %d is already an Undead Paladin outfit" % dbc.u32(old, 0))
        existing = dbc.by_id(row_id)
        if existing is not None:
            if existing[4:6] != bytes((RACE_UNDEAD, CLASS_PALADIN)):
                sys.exit("CharStartOutfit.dbc: row %d is in use by something else" % row_id)
            existing[:] = row
        else:
            dbc.rows.append(row)
    return dbc, "rows %s" % ", ".join(str(i) for i in OUTFIT_IDS.values())


def add_undead(path, fields, expected, check_field, race_field, name):
    """Adds Undead to the RaceMask (field race_field) of each row, after checking field
    check_field holds the expected value so a wrong or reordered file is refused."""
    dbc = Dbc(path, fields, fields * 4)
    for row_id, value in expected.items():
        row = dbc.by_id(row_id)
        if row is None or dbc.u32(row, check_field) != value:
            sys.exit("%s: row %d isn't the expected one (%d); wrong file?" % (name, row_id, value))
        dbc.set_u32(row, race_field, dbc.u32(row, race_field) | UNDEAD_BIT)
    return dbc


def build(src, out):
    os.makedirs(out, exist_ok=True)
    paths = {name: os.path.join(src, name) for name in FILES}
    for name, path in paths.items():
        if not os.path.isfile(path):
            sys.exit("%s is missing (the four files must be named exactly %s)" % (path, ", ".join(FILES)))

    dbc, note = char_base_info(paths["CharBaseInfo.dbc"])
    dbc.write(os.path.join(out, "CharBaseInfo.dbc"))
    print("CharBaseInfo.dbc: %s (%d pairs)" % (note, len(dbc.rows)))

    dbc, note = char_start_outfit(paths["CharStartOutfit.dbc"])
    dbc.write(os.path.join(out, "CharStartOutfit.dbc"))
    print("CharStartOutfit.dbc: %s (%d rows)" % (note, len(dbc.rows)))

    # SkillRaceClassInfo: ID, SkillID, RaceMask, ... (RaceMask is field 2)
    dbc = add_undead(paths["SkillRaceClassInfo.dbc"], 8, SKILL_RACE_CLASS, 1, 2, "SkillRaceClassInfo.dbc")
    dbc.write(os.path.join(out, "SkillRaceClassInfo.dbc"))
    print("SkillRaceClassInfo.dbc: row 886 covers Undead (%d rows)" % len(dbc.rows))

    # SkillLineAbility: ID, SkillLine, Spell, RaceMask, ... (RaceMask is field 3)
    dbc = add_undead(paths["SkillLineAbility.dbc"], 14, SKILL_LINE_ABILITY, 2, 3, "SkillLineAbility.dbc")
    dbc.write(os.path.join(out, "SkillLineAbility.dbc"))
    kind = "the stock file" if len(dbc.rows) == STOCK_SLA_ROWS else "a patched file"
    print("SkillLineAbility.dbc: %d spells cover Undead (%d rows: %s)" % (len(SKILL_LINE_ABILITY), len(dbc.rows), kind))


# --- MPQ (same StormLib calls and flags as mod-retail-professions' build_gear_patch.py) ----------

def stormlib():
    lib = ctypes.CDLL(os.environ.get("STORMLIB", "/usr/local/lib/libstorm.dylib"))
    handle = ctypes.c_void_p
    lib.SFileCreateArchive.argtypes = [ctypes.c_char_p, ctypes.c_uint, ctypes.c_uint, ctypes.POINTER(handle)]
    lib.SFileAddFileEx.argtypes = [handle, ctypes.c_char_p, ctypes.c_char_p, ctypes.c_uint, ctypes.c_uint, ctypes.c_uint]
    lib.SFileCloseArchive.argtypes = [handle]
    # They return a C++ bool, one byte: read as ctypes' default int, false can read as true.
    for name in ("SFileCreateArchive", "SFileAddFileEx", "SFileCloseArchive"):
        getattr(lib, name).restype = ctypes.c_bool
    return lib, handle


def pack(out, folder):
    lib, handle = stormlib()
    if os.path.exists(out):
        os.remove(out)
    h = handle()
    # MPQ v1 with a listfile and attributes; each file zlib-compressed.
    if not lib.SFileCreateArchive(out.encode(), 0x00300000, 16, ctypes.byref(h)):
        sys.exit("can't create %s" % out)
    for name in FILES:
        src = os.path.join(folder, name)
        if not lib.SFileAddFileEx(h, src.encode(), ("DBFilesClient\\" + name).encode(), 0x80000200, 0x02, 0x02):
            sys.exit("can't add %s" % name)
    lib.SFileCloseArchive(h)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--dbc-dir", required=True, help="folder with the client's current " + ", ".join(FILES))
    parser.add_argument("--out", help="the patch MPQ to write, e.g. patch-enUS-6.MPQ (needs StormLib)")
    parser.add_argument("--dbc-out", help="folder to write the four changed DBCs to (to pack them yourself)")
    args = parser.parse_args()
    if not args.out and not args.dbc_out:
        parser.error("nothing to do: give --out and/or --dbc-out")
    if args.dbc_out and os.path.abspath(args.dbc_out) == os.path.abspath(args.dbc_dir):
        parser.error("--dbc-out must be a different folder from --dbc-dir")

    work = tempfile.mkdtemp(prefix="undead-paladin-")
    try:
        folder = args.dbc_out or work
        build(args.dbc_dir, folder)
        if args.out:
            os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
            pack(args.out, folder)
            print("%s: %d files" % (args.out, len(FILES)))
    finally:
        shutil.rmtree(work)


if __name__ == "__main__":
    main()
