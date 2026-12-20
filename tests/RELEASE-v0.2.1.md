# tigr_pe v0.2.1 review candidate

Status: prepared on codex/tigr-pe-owner-update; owner review required before
merge, main push, tag, release publication, catalog generation or compiler
vendor integration. Module root E:/github/tigr_pe remains at a6ac9b6 and clean.
No compiler source or other agent worktree is modified.

## Scope and ownership

- Ownership commit 7293697: PeImageNames base owns dll_names, fn_names and
  error; scalar/flat-int-list PeImage inherits its mask. Public constructor,
  fields and root compatibility imports remain. No compiler policy change.
- EFI commit 3a274fc: upstream subsystem 10 writer/verifier behavior from
  compiler vendor/tigr_pe at 32481eb5, export the constant through pe and
  pe_writer, add EFI/COFF regression, attribution, docs and catalog metadata.
- Canonical code: pe/images/pe_writer.tg and pe/images/pe_inspect.tg.
  Entry points: pe/__init__.tg and pe_writer.tg. Tests: tests/test_pe_lifetime.tg,
  tests/test_pe_efi.tg and tests/run_tests.ps1. Docs/licenses: README.md,
  pe/MODULE_MAP.md, pe/LICENSE-UPSTREAM and pe/docs/*.md. Release: update.json.
- No separate COFF object-file API exists in the compared compiler vendor.
  Its useful differences are EFI subsystem acceptance in writer and verifier.

## Proof

All observations use the current compiler, not released DaoMai 0.2.29.
Windows compiler: F:/tigr-release-checks/target-env-integration/daomai.exe
SHA-256: 9D11B0EA28DA5E94A9A553087447DC19AA27FF422609FE67D2F27325DF6EAF97.
It reports DaoMai 0.2.37, build commit working-tree, build source dirty.
The parent supplied the self-hosted compiler and its build scripts; source
reference is 32481eb5, including inherited-mask prerequisite 961d5c54. Exact
source identity is not embedded in this compiler, so the executable digest
and parent build-script provenance are authoritative for these observations.
Linux compiler SHA-256:
be13c572af02e0a582e3ffd9e70ffbbf635771cb1b3858d51bb8bccd9aeef9b3.
Dependency tigr_bytesutil checkout: cbfa0da85ff382ae563d6d1a60ffe368808ab6f9.

| Probe, Windows release + mem-stats + mem-debug | 1 | 10 | 50 | 100 |
| --- | ---: | ---: | ---: | ---: |
| Official v0.2.0 constructor live blocks | 22 | 220 | 1100 | 2200 |
| Updated constructor live blocks | 0 | 0 | 0 | 0 |
| Official populated/returned/shared aliases live blocks | 125 | 1250 | 6250 | 12500 |
| Updated populated/returned/shared aliases live blocks | 0 | 0 | 0 | 0 |

The updated alias probe alloc/free counts are 279/279, 2736/2736,
13656/13656 and 27306/27306. This probe constructs several builders, so its
125-block original slope is distinct from the isolated 22-block constructor.
Linux passes both functional probes at all counts. Linux emits no memory
counters for these flags; no Linux heap-zero assertion is made.

Windows and Debian WSL Linux each pass the 174 official structural checks,
including malformed/truncated inputs, plus EFI and lifetime checks. All seven
PE demos, all-byte output and four EFI variants match the parent vendor byte
for byte on both hosts. PE demos also match official v0.2.0. EFI tests cover
AMD64 COFF/PE32+ fields, relocation/fixed base, optional DOS stubs, unknown
subsystems and empty code. Firmware boot is not tested.

The real SSA module-compilation fixture was built twice against one frozen
parent compiler-source snapshot, changing only the PE module search path.
Both emitted the known PE SHA-256
9B2B7CA3E3836712DBBED8EC91611133DA87D4503BEA4E20247748C6313F573F.
The product runs successfully. The snapshot file manifest is recorded outside
this repository; the compiler worktree is untouched.

The extracted candidate ZIP passes all structural/EFI/lifetime checks and
produces identical images. Windows packaged demo smoke exit codes:
exit42=42, gui_fixed=7, hello=0, data=130, no_import=9, multi_dll=1685
(screen width + 5 on this host), reloc=0 (ASLR relocation verified).

Release-only measurements use 10,000 populated/alias iterations, one warmup
pair then five alternating pairs. Windows sampled peak working set ranges
71,766,016..72,572,928 bytes before and 3,051,520 bytes after. Debian GNU time
maximum RSS is 59,328 KiB before and 584..624 KiB after. Windows samples every
5 ms; these are process working-set observations, not allocator byte counts.
Elapsed samples are retained without a speedup claim. No debug/instrumented
binary is used for RSS. Measurements are host-specific and do not isolate
OS cache effects. Performance sources/scripts/measurements live in the
coordination repository's work/tigr-pe-owner-update, not the module package.

## Prepared package and release plan

The deterministic source ZIP tigr_pe-v0.2.1.zip contains 22 files, 140857 bytes.
SHA-256: a5f9b9b055aed9c59cff4afdf149803841a2cb3c6a227f25a16a97f075433a5c.
It retains all five import entries, canonical sources, docs, upstream notices
and a root license injected by the official packer. Tests, coordination work,
compiler sources and update.json are excluded by the packer. update.json on
this branch prepares latest v0.2.1, the exact release URL/digest, dependency
tigr_bytesutil v0.2.0, and actually tested windows-x64/linux-x64 hosts.
The package is source-only; there is no compiler host asset release here.

After parent review explicitly authorizes continuation:

1. Fetch/recheck origin/main and upstream releases. Resolve new upstream
   changes in the isolated branch and rerun affected checks if needed.
2. Owner-merge the reviewed commits to main. Verify the main checkout is
   clean and the same package bytes result. Run the official packer with
   -CheckOnly (the layout-check-only gate) and -Tag v0.2.1, with
   GITHUB_REPOSITORY=conkiubebong/tigr_pe. If packaged content changed, update
   the digest and repeat verification before release.
3. Push reviewed main and an annotated v0.2.1 tag at the metadata commit.
   Publish the exact ZIP to a release initially not marked latest. Use the
   authenticated GitHub API (or gh if available), keeping credentials out of
   logs. tigr_module.ps1 info was used for existing-module discovery; do not
   run create/claim (they intentionally refuse existing repositories).
   Its release action publishes immediately and uses a lightweight tag, so
   the explicit reviewed-main/annotated-tag workflow is required here.
4. Require GitHub asset digest sha256:<the exact digest above>. Download the
   public release URL and verify its SHA-256 and ZIP entry contents again.
   Keep v0.2.0 available if upload/download/digest checks are incomplete.
5. In separate clean projects, run daomai install -y tigr_bytesutil-0.2.0
   and daomai install -y tigr_pe-0.2.1, then the documented quick start and
   EFI import smoke. Run the structural and lifetime checks with the exact
   installed sources on Windows/Linux. Use the inherited-mask-capable
   compiler for the Windows heap claim. Also check unpinned install after
   marking the verified release latest.
6. Only after download, digest and install proof, mark the release latest.
   Run catalog/build_catalog.ps1 and -Check in the coordination repo after
   the official release. Parent may then replace compiler vendor code from
   the verified official asset, preserving its separate native worker and
   BuildInvocation work. This task does not perform that integration.
7. Retain this branch/worktree for review. Cleanup only after owner merge,
   publication and tests, preserving all unrelated dirty work.

## Evidence paths

Raw products/logs/CSV/provenance/SHA256SUMS:
F:/tigr-release-checks/tigr-pe-owner-update

Coordination workloads and reproducible scripts:
E:/github/tigr-anything/work/tigr-pe-owner-update

TEMP/TMP: F:/tigr-target/tmp. No Python was used.
