# Benchmarks

Hot-path benchmarks for shabdakosh, ported from the Rust oracle
(`3.1.3:rust-old/benches/benchmarks.rs`, criterion) to `benches/hotpath.bcyr`.

Run with:

```sh
cyrius bench            # auto-discovers benches/
```

## 3.4.0 against 3.3.0

2026-12-30, x86_64 Linux, Ryzen 7 5800H, cyrius 6.7.24, a quiet machine (a load of 1.4). Three runs of each in turn, and the
lowest of the three. 3.4.0 has 22,985 words and 3.3.0 has 10,617, so a row that goes through all of them is 2.2 times the work.

| Benchmark | 3.3.0 | 3.4.0 | Ratio |
|---|---:|---:|---:|
| static first lookup | 23.0 µs | 35.3 µs | 1.54 |
| dict english construction | 5.75 ms | 14.08 ms | 2.45 |
| **dict lookup hit** | 77 ns | **76 ns** | 0.99 |
| dict lookup miss | 81 ns | 82 ns | 1.01 |
| dict lookup hit, capitals | 89 ns | 89 ns | 1.00 |
| **static lookup hit** | 72 ns | **73 ns** | 1.01 |
| static lookup miss | 74 ns | 79 ns | 1.07 |
| static lookup hit, capitals | 73 ns | 74 ns | 1.01 |
| trie construction | 4.56 ms | 11.32 ms | 2.48 |
| trie prefix search `'pre'` | 4.43 ms | 11.19 ms | 2.52 |
| trie search, prebuilt (`comp`, `th`, `psych`) | 23.2 µs | 58.8 µs | 2.54 |
| binary serialize | 5.26 ms | 12.28 ms | 2.33 |
| binary deserialize | 4.99 ms | 12.15 ms | 2.43 |
| to_cmudict | 9.66 ms | 21.46 ms | 2.22 |
| to_ipa | 8.52 ms | 18.77 ms | 2.20 |
| to_json | 23.45 ms | 54.12 ms | 2.31 |

**Size:** the bundle is 1,146,763 bytes (713,568), the word data 694,261 (325,592) and the hash table 122,538 (58,012). A program
that uses it grows by about 432 KB (shabda, vansh, hoosh and dhvani alike).

## 3.3.0 against 3.2.0

2026-12-25, x86_64 Linux: 3.3.0 on cyrius 6.7.24 and 3.2.0 on cyrius 6.7.18, ten runs of each in turn.
The machine was busy with other work (a load of about 70), so the times are longer than an idle machine's and
only the comparison counts. Each number is the lowest mean of the ten runs.

| Benchmark | 3.2.0 | 3.3.0 | Change |
|---|---:|---:|---:|
| static first lookup | 51.7 µs | 37.6 µs | -27 % |
| dict english construction | 22.6 ms | 13.8 ms | -39 % |
| **dict lookup hit** | 353 ns | **188 ns** | -47 % |
| dict lookup miss | 403 ns | 216 ns | -46 % |
| dict lookup hit, capitals | 389 ns | 197 ns | -49 % |
| **static lookup hit** | 261 ns | **170 ns** | -35 % |
| static lookup miss | 299 ns | 159 ns | -47 % |
| static lookup hit, capitals | 277 ns | 163 ns | -41 % |
| trie construction | 14.8 ms | 12.0 ms | -19 % |
| trie prefix search `'pre'` | 19.8 ms | 16.0 ms | -19 % |
| trie search, prebuilt (`comp`, `th`, `psych`) | 77.4 µs | 56.9 µs | -26 % |
| binary serialize | 20.4 ms | 14.8 ms | -27 % |
| binary deserialize | 26.2 ms | 16.3 ms | -38 % |
| to_cmudict | 36.5 ms | 24.7 ms | -32 % |
| to_ipa | 32.7 ms | 23.9 ms | -27 % |
| to_json | 127.7 ms | 69.6 ms | -45 % |

The dictionary lookups also stopped allocating in 3.3.0 (16 bytes a lookup, and a lowercase copy for a word
with capitals, before). Nothing else was changed for speed, so the rest is the compiler and the stdlib.

## 3.1.3, on 2026-11-17

- **Date**: 2026-11-17
- **Toolchain**: cyrius 6.7.18
- **Revision**: 3.1.3 (the M3 sweep)
- **Platform**: Linux 7.3.4-arch1-2, x86_64
- **Dictionary**: base English (`_cmudict_data.cyr`), ~10,617 entries

| Benchmark | Avg | Min | Max | Iters |
|---|---:|---:|---:|---:|
| static first lookup | 39.0 µs | 39.0 µs | 39.0 µs | 1 |
| dict english construction | 8.822 ms | 8.822 ms | 8.822 ms | 10 |
| **dict lookup hit** | **150 ns** | 150 ns | 150 ns | 200,000 |
| dict lookup miss | 228 ns | 228 ns | 228 ns | 200,000 |
| dict lookup hit, capitals | 192 ns | 192 ns | 192 ns | 2,000 |
| **static lookup hit** | **116 ns** | 116 ns | 116 ns | 200,000 |
| static lookup miss | 125 ns | 125 ns | 125 ns | 200,000 |
| static lookup hit, capitals | 117 ns | 117 ns | 117 ns | 200,000 |
| trie construction | 8.042 ms | 8.042 ms | 8.042 ms | 10 |
| trie prefix search `'pre'` | 6.821 ms | 6.312 ms | 8.250 ms | 500 |
| trie search, prebuilt (`comp`, `th`, `psych`) (new) | 32.2 µs | 31.6 µs | 33.2 µs | 500 |
| binary serialize | 6.862 ms | 6.781 ms | 6.869 ms | 20 |
| binary deserialize | 7.928 ms | 7.887 ms | 7.987 ms | 20 |
| to_cmudict | 13.046 ms | 13.046 ms | 13.046 ms | 10 |
| to_ipa | 12.673 ms | 12.673 ms | 12.673 ms | 10 |
| to_json | 34.963 ms | 34.963 ms | 34.963 ms | 10 |

Rows whose min and max equal the average were timed by `lib/bench` as a single window.

**Against 3.1.2**, from alternating runs of this tree and a `git archive` of the 3.1.2 commit on
the same machine (five pairs). The comparison is the trustworthy part: single runs moved a whole
column by ~10% at times today.

- **Construction, dictionary lookups, trie construction and `to_json`** are unchanged within
  their spread. `dict lookup miss` remains the noisiest row (3.1.2 itself read 167–389 ns today).
- **Static lookups are faster** (hit ~113–116 ns against ~125–131). A single pass now finds the
  word's length and whether it needs Unicode lowercasing, where `strlen` used to make its own
  pass.
- **The format layer costs more, and the cost is the new checks** (ADR 005):
  - `to_ipa` +12%: the writer checks whether adjacent symbols would merge, through a precomputed
    continuation bitmap;
  - `to_cmudict` +8–10% and the binary serializer +1–8%: they validate each word before
    writing it;
  - the binary deserializer +6–14%: it checks every value as well as every length.
- **The new prebuilt-trie row** is the Rust bench's own workload: three prefix searches on one
  trie. The `'pre'` row rebuilds the trie per call, so it is mostly construction.

## Reading the numbers

- **Dictionary lookup is the headline** and meets the O(1) design goal: **~145-160 ns per hit**,
  ~170-180 ns per miss — a single `lib/hashmap` probe with **no allocation** (since 3.3.0; the
  fast path, `shbdk_is_lower_cstr`, skips the lowercase copy for already-lowercase words, and
  the others are lowercased on the stack). shabdakosh is dictionary-first: this is the path that matters.
- **Construction is a one-time ~8 ms** (load the ~10.6k entries into a fresh hashmap).
- **The static dictionary skips construction** (3.1.2). Like the Rust `phf` feature, it looks
  words up through a perfect hash baked at build time (`gen_cmudict` writes it), so nothing is
  loaded: the first lookup in a process costs ~35 µs, in which it allocates and clears the 85 KB
  slot cache and decodes one entry. A hit is ~124 ns, faster than the hashmap's ~145 ns, because it is
  one hash, one table read and one compare with no probing. A miss is the same cost as a hit
  (~125 ns, against ~180 ns), and a capitalised word costs nothing extra: the hash and the compare
  fold A-Z themselves, where the dictionary lookup lowercases the word first (~185 ns).
- **Every export sorts its keys** (since 3.1.0 for binary and JSON), so the same dictionary gives
  the same bytes in any process. The sort has its own merge sort, about 2.4 ms for the 10,617
  keys (9.5 ms through the generic one it replaced). That is most of the gap between
  **binary serialize (6.4 ms)**, which writes sorted, and the 2.4 ms recorded here in July, when it
  wrote in hash order. It is a smaller share of `to_cmudict` / `to_ipa` (~11-12 ms) and of
  `to_json` (~34 ms), whose cost is mostly building the JSON tree.
- **Binary deserialize (7.1 ms)** and **trie build/search (~6.4 ms)** are
  alloc-heavy whole-dictionary operations, benched at modest iteration counts because the CYRIUS
  bump allocator never frees (high-N loops would exhaust the arena, not reflect steady state).

## Methodology

- The alloc-free **lookup** path is **batch-timed** (`bench_run_batch`, 200 rounds × 1000 calls)
  to amortize the ~40 ns per-call `clock_gettime` overhead — otherwise clock overhead would
  dominate a sub-200 ns operation.
- Alloc-heavy ops (construction, binary, trie, prefix search) use per-call timing at **modest N**;
  each iteration allocates (a fresh dict / a ~2 MB binary buffer / trie nodes / a results vec) and
  the bump allocator never frees, so N is kept small enough to stay within the arena while still
  giving a stable average.
- Numbers are single-machine and indicative, not a cross-platform guarantee. History is tracked in
  [`benches/history.csv`](../benches/history.csv).
