# tigr-pe

Build and inspect Windows x64 PE32+ executable images from Tigr.

## Capabilities

Install with `daomai install tigr-pe`. Imports: `pe`, `pe_demos`, `pe_fileio`, `pe_inspect`, `pe_writer`. Depends on `tigr-bytesutil`. See the [consumer example](#import).

| Task | Public API | Source owner |
| --- | --- | --- |
| Emit PE32+ images with sections, DLL imports and DIR64 relocations | `PeImage`, `pe_add_import`, `pe_layout`, `pe_add_reloc64`, `pe_emit` | `pe/images/pe_writer.tg` |
| Inspect image headers, sections, import tables and relocations | `pe_verify`, `pe_headers_ok`, `pe_list_sections`, `pe_list_imports`, `pe_count_relocs` | `pe/images/pe_inspect.tg` |
| Generate demo executable images and write their bytes to disk | `pe_demo_exit42`, `pe_demo_hello`, `pe_write_binary` | `pe/samples/pe_demos.tg`, `pe/storage/pe_fileio.tg` |

Build and inspect images on Windows x64 and Linux x64. The emitted images target Windows x64 PE32+ and use caller-supplied machine code.

## Install

```sh
daomai install tigr-bytesutil-0.1.5
daomai install tigr-pe
```

## Import

Save as `app.tg` and run `daomai run app.tg`.

```tigr
from pe_demos import pe_demo_exit42
from pe_inspect import pe_headers_ok, pe_list_sections

image = pe_demo_exit42()
print(pe_headers_ok(image))
print(pe_list_sections(image))
```

The example produces a valid PE header and lists the sections of the demo executable. The library builds and verifies PE images on Windows x64 and Linux x64. The generated images target Windows x64.

## Source layout

The main package is `pe`. Use `from pe import PeImage` for the package entry point. The function groups live in `pe/images/`, `pe/storage/`, `pe/samples/`. The ZIP also exposes the existing import names through the compatibility entries at the repository root. When building directly from a checkout, include the repo root in the search paths.

## API reference

Each heading is a public import name. `pe_writer.PeImage` stores image options, sections, imports, relocations and the builder's error state. Create it with `pe_new`, select `PE_SUBSYSTEM_CONSOLE` or `PE_SUBSYSTEM_GUI`, add imports and data, call `pe_layout`, then pass the instruction bytes and entry offset to `pe_emit`.

### `pe_demos`

- `pe_demo_finish(pe: PeImage, code: list[int], name: str) -> list[int]` — Finish a demo image using the supplied code.
- `pe_demo_exit_code(exit_code: int, subsystem: int, dynamic_base: bool, dos_stub: bool) -> list[int]` — Build a demo that exits with the given code and image options.
- `pe_demo_exit42() -> list[int]` — Build a console image that exits with code 42.
- `pe_demo_gui_fixed() -> list[int]` — Build a fixed-base GUI-subsystem image.
- `pe_demo_hello() -> list[int]` — Build a console image that prints a message.
- `pe_demo_multi_dll() -> list[int]` — Build an image importing functions from three DLLs.
- `pe_demo_data() -> list[int]` — Build an image with initialized and zero-filled data.
- `pe_demo_reloc() -> list[int]` — Build an image with a 64-bit base relocation.
- `pe_demo_no_import() -> list[int]` — Build an image with no imported DLLs.

### `pe_fileio`

- `pe_hex_text(content: list[int]) -> str` — Encode image bytes as hexadecimal text.
- `pe_file_equals(path: str, content: list[int]) -> bool` — Compare a file against the supplied bytes.
- `pe_write_binary(path: str, content: list[int]) -> bool` — Write image bytes to disk.

### `pe_inspect`

- `pe_hex(v: int) -> str` — Format a number in hexadecimal.
- `pe_u64le_at(image: list[int], i: int) -> int` — Read a little-endian 64-bit value at a file offset.
- `pe_headers_ok(image: list[int]) -> bool` — Check PE header structure.
- `pe_section_count(image: list[int]) -> int` — Read the number of sections.
- `pe_section_header_offset(image: list[int], index: int) -> int` — Find the file offset of a section header.
- `pe_section_name(image: list[int], index: int) -> str` — Read the name of a section.
- `pe_rva_to_offset(image: list[int], rva: int, size: int) -> int` — Translate an RVA range to a file offset.
- `pe_rva_in_image(image: list[int], rva: int, size: int) -> bool` — Check whether an RVA range lies within the image.
- `pe_read_name(image: list[int], rva: int) -> str` — Read a name at an RVA.
- `pe_dir_rva(image: list[int], index: int) -> int` — Read the RVA of a data directory.
- `pe_dir_size(image: list[int], index: int) -> int` — Read the size of a data directory.
- `pe_entry_rva(image: list[int]) -> int` — Read the entry point RVA.
- `pe_list_sections(image: list[int]) -> list[str]` — List section names.
- `pe_list_imports(image: list[int]) -> list[str]` — List imported DLLs and symbols.
- `pe_count_relocs(image: list[int]) -> int` — Count base relocations.
- `pe_verify(image: list[int]) -> list[str]` — Return diagnostics for an image.
- `pe_verify_tables(image: list[int], bad: list[str]) -> None` — Append table validation errors to the caller’s list.

### `pe_writer`

- `pe_align(value: int, alignment: int) -> int` — Round a value up to an alignment.
- `pe_append_u16le(v: int, out: list[int]) -> None` — Append a 16-bit little-endian value.
- `pe_append_u64le(v: int, out: list[int]) -> None` — Append a 64-bit little-endian value.
- `pe_append_zeros(out: list[int], count: int) -> None` — Append the requested number of zero bytes.
- `pe_pad_to(out: list[int], length: int) -> None` — Pad the buffer with zeros to a minimum length.
- `pe_append_ascii(out: list[int], s: str) -> None` — Append ASCII bytes.
- `pe_is_plain_name(s: str) -> bool` — Check whether a name is compatible with the writer.
- `pe_fail(pe: PeImage, message: str) -> None` — Record a writer error.
- `pe_code_hex(code: list[int], hex_text: str) -> None` — Append instruction bytes from hexadecimal text.
- `pe_append_i32le(v: int, out: list[int]) -> None` — Append a signed 32-bit little-endian value.
- `pe_code_rel32(code: list[int], text_rva: int, target_rva: int, trailing: int) -> None` — Append a relative 32-bit displacement.
- `pe_new(subsystem: int) -> PeImage` — Create a PE32+ image builder.
- `pe_add_import(pe: PeImage, dll: str, name: str) -> int` — Register a DLL and symbol for the import table.
- `pe_add_rdata(pe: PeImage, content: list[int], alignment: int) -> int` — Add aligned read-only bytes.
- `pe_add_rdata_ascii(pe: PeImage, text: str) -> int` — Add a NUL-terminated read-only ASCII string.
- `pe_add_data(pe: PeImage, content: list[int], alignment: int) -> int` — Add aligned initialized writable bytes.
- `pe_add_bss(pe: PeImage, size: int, alignment: int) -> int` — Reserve aligned zero-initialized writable storage.
- `pe_layout(pe: PeImage, code_capacity: int) -> None` — Assign sections and reserve code capacity.
- `pe_text_rva(pe: PeImage) -> int` — Get the code section RVA.
- `pe_iat_rva(pe: PeImage, import_index: int) -> int` — Resolve an import index to its IAT slot RVA.
- `pe_rdata_rva(pe: PeImage, offset: int) -> int` — Resolve a read-only data offset to an RVA.
- `pe_data_rva(pe: PeImage, offset: int) -> int` — Resolve an initialized data offset to an RVA.
- `pe_bss_rva(pe: PeImage, offset: int) -> int` — Resolve a zero-filled data offset to an RVA.
- `pe_va(pe: PeImage, rva: int) -> int` — Convert an RVA to a preferred virtual address.
- `pe_add_reloc64(pe: PeImage, slot_rva: int) -> None` — Register a slot for a DIR64 relocation.
- `pe_patch_data_u64(pe: PeImage, offset: int, value: int) -> None` — Write a 64-bit value to initialized data.
- `pe_encode_relocs(sorted_rvas: list[int]) -> list[int]` — Encode sorted relocation RVAs into PE blocks.
- `pe_checksum(image: list[int]) -> int` — Compute the PE checksum.
- `pe_append_section_header(out: list[int], name: str, vsize: int, rva: int, raw_size: int, raw_ptr: int, flags: int) -> None` — Append a section table record.
- `pe_emit(pe: PeImage, code: list[int], entry_offset: int) -> list[int]` — Serialize the image with the supplied code and entry offset.

## Verification

Copy `tests/test_pe_writer.tg` into a consumer project with the dependencies installed. Create an `out/` directory in that project, then build and run the test. The suite checks image layout, imports, relocation records, malformed headers and binary output. It reports `RESULT: passed=174 failed=0` on Windows x64 and Linux x64.

See the [module map](MODULE_MAP.md) for source files and dependency edges. The source is available under [MIT](LICENSE-MIT) or [Apache 2.0](LICENSE-APACHE).

