# tigr_pe

Build and inspect Windows x64 PE32+ executable images from Tigr. You supply the machine code, data and DLL imports; the writer lays out the file and returns its bytes. Tested on Windows x64 and Linux x64. The images it produces run on Windows x64.

## Install

```sh
daomai install tigr-bytesutil-0.1.5
daomai install tigr_pe
```

## Quick start

Save as `app.tg` and run `daomai run app.tg`.

```tigr
from pe_demos import pe_demo_exit42
from pe_inspect import pe_headers_ok, pe_list_sections

image = pe_demo_exit42()
print(pe_headers_ok(image))
print(pe_list_sections(image))
```

It prints `True`, then the sections of a demo executable that exits with code 42.

## Imports

| Import | Gives | Page |
|---|---|---|
| `pe` | the main entry: the image builder and `pe_verify` | [API reference](pe/docs/api.md#pe) |
| `pe_writer` | the image builder: imports, data, relocations, emit | [Building images](pe/docs/building-images.md) |
| `pe_inspect` | header, section, import and relocation checks | [Inspecting images](pe/docs/inspecting-images.md) |
| `pe_demos` | ready-made demo executables | [Demos and file output](pe/docs/demos-and-files.md) |
| `pe_fileio` | write image bytes to disk and compare them | [Demos and file output](pe/docs/demos-and-files.md#writing-files) |

Full index: [pe/docs/README.md](pe/docs/README.md). Licence: [MIT](pe/LICENSE-MIT) or [Apache-2.0](pe/LICENSE-APACHE).
