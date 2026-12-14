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

When building directly from a checkout, add the repository root and `tigr-bytesutil` to the search paths with `--path`. Files and dependencies are listed in the [module map](../MODULE_MAP.md).

## Tests

The test is `tests/test_pe_writer.tg` in the repository (it is not part of the release ZIP). It writes into an `out/` directory under the current directory, which must exist:

```sh
mkdir out
daomai run --path <tigr-pe> --path <tigr-bytesutil> <tigr-pe>/tests/test_pe_writer.tg
```

It checks image layout, imports, relocation records, malformed headers and binary output, and ends with `RESULT: passed=174 failed=0`. Read that line to tell whether it passed. It does not run the executables it writes to `out/`; on Windows x64 you can run them and compare with the [demo table](demos-and-files.md#demo-executables).
