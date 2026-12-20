# Development

## Source layout

| Path | Content |
|---|---|
| `pe/images/pe_writer.tg` | the builder |
| `pe/images/pe_inspect.tg` | the readers and verifier |
| `pe/samples/pe_demos.tg` | demo programs |
| `pe/storage/pe_fileio.tg` | file output |
| `pe/__init__.tg` | the `pe` entry point |
| `pe_writer.tg`, `pe_inspect.tg`, `pe_demos.tg`, `pe_fileio.tg` | root entries that keep the import names |

When building directly from a checkout, add the repository root and `tigr_bytesutil` to the search paths with `--path`. Files and dependencies are listed in the [module map](../MODULE_MAP.md).

## Tests

The test is `tests/test_pe_writer.tg` in the repository (it is not part of the release ZIP). It writes into an `out/` directory under the current directory, which must exist:

```sh
mkdir out
daomai run --path <tigr_pe> --path <tigr_bytesutil> <tigr_pe>/tests/test_pe_writer.tg
```

It checks image layout, imports, relocation records, malformed headers and binary output, and ends with `RESULT: passed=174 failed=0`. Read that line to tell whether it passed. It does not run the executables it writes to `out/`; on Windows x64 you can run them and compare with the [demo table](demos-and-files.md#demo-executables).

## Owner lifetime regression

`tests/test_pe_lifetime.tg` checks empty and populated builders, returned owner
and list aliases, and shared name/data lists after releasing either owner.
Build with `--release --mem-stats --mem-debug`, the same two search paths as
above, and run the executable with each of `1`, `10`, `50`, `100`.
Each run must print `PeImage lifetime: OK` and report `live=0`.

The heap requirement needs the compiler's inherited reference-mask merge
(Tigr commit `961d5c5458ccad058ab013395dd3ea9080f9cda8`). The tested Windows
DaoMai identifies as source-only 0.2.37, not the released 0.2.29; the older
release is not evidence for zero retained blocks. `PeImageNames` holds the
three managed fields (`dll_names`, `fn_names`, `error`); `PeImage` keeps its
scalar and flat integer-list fields and inherits those reference bits.
This changes the owner layout without widening compiler eligibility rules.
All existing `PeImage` fields, constructor arguments and root imports remain.

## EFI/COFF regression

`tests/test_pe_efi.tg` checks subsystem 10, AMD64 COFF/PE32+ headers,
relocations, fixed-base output, DOS stub options, invalid subsystems and
empty code. Run it with the same search paths and an existing `out/`
directory. It prints `EFI/COFF: OK` and writes four deterministic `.efi`
images. `tests/run_tests.ps1` runs all three test files, including the
functional lifetime checks; use the instrumented build above for heap proof.
