# shabdakosh

[![version](https://img.shields.io/badge/version-3.3.0-blue.svg)](VERSION)
[![license](https://img.shields.io/badge/license-GPL--3.0--only-green.svg)](LICENSE)
[![language](https://img.shields.io/badge/language-CYRIUS-orange.svg)](cyrius.cyml)

**shabdakosh** (Sanskrit: *dictionary*) — the pronunciation dictionary for
[AGNOS](https://github.com/MacCracken). A **CYRIUS** (`.cyr`) library: a
dictionary-first grapheme→phoneme store mapping words to sequences of
[svara](https://github.com/MacCracken/svara) `SVARA_PH_*` phonemes, with
ARPABET/IPA/X-SAMPA notation bridges and CMUdict/PLS/SSML/JSON I/O.

> This is a **CYRIUS port** of a 7,085-line Rust library, complete since 3.0.0. It is
> no longer a Rust crate: the API is flat, `shbdk_`-prefixed C-style functions
> (`shbdk_dict_lookup`, `shbdk_parse_cmudict`, …) — no methods, traits,
> generics, `Cargo.toml`, or crates.io. Consumers pull `dist/shabdakosh.cyr`.

## Features

- **Pronunciation lookup** — 10k+ entry base English dictionary (ARPABET/IPA ↔ svara phonemes, with CMUdict's lexical stress on every vowel), a user overlay, O(1) hashmap lookup (~150 ns/hit), plus `merge`/`diff`, coverage analysis, streaming lookup, a prefix trie, heteronym context, and a G2P fallback chain.
- **I/O formats** — CMUdict / IPA / PLS / SSML text codecs (hand-written), JSON via the bayan DOM, and a compact hand-rolled binary format. Readers check what they read and say why they fail (`shbdk_last_error()`); writers refuse what would not load back. Every record type has a JSON codec. `LazyDict` gives mmap-backed loading (with a `file_read_all` fallback).
- **Validation & detection** — varna-backed phoneme-inventory validation and syllable-aware phonotactics validation for every language varna profiles, plus script/language detection over a strict UTF-8 decoder.
- **WASM + static dict** — a `WasmDict` binding surface and a static English dictionary over a compile-time perfect hash (no load; ~124 ns/hit, allocation-free on a miss).
- **Generated data** — the base CMUdict is checked-in as a single `.cyr` module (`src/dictionary/_cmudict_data.cyr`, from `gen_cmudict.cyr`, the port of the Rust `build.rs`); it fits under the distlib 1 MB per-module cap (toolchain 6.4.10). The same generator writes the static dictionary's perfect hash (`_static_phf_data.cyr`).
- **Sakshi errors** — no panics; fallible functions return a sakshi packed-i64 code (`0 == ok`, test with `shbdk_is_err`) or a payload pointer (`0` == none).

## Quick Start

```sh
cyrius deps                                  # resolve dependencies (svara, varna, stdlib)
cyrius build src/main.cyr build/shabdakosh   # compile the smoke binary
cyrius test tests                            # run all .tcyr suites
```

## Usage

Names are flat and `shbdk_`-prefixed. A pronunciation is a `vec` of svara
`SVARA_PH_*` integer ordinals; `shbdk_dict_lookup` returns that vec, or `0`
when the word is absent.

```cyrius
# Load the base English dictionary (10k+ entries).
var d = shbdk_dict_english();

# Look up a word -> vec of SVARA_PH_* phonemes, or 0 if not found.
var ph = shbdk_dict_lookup(d, "hello");
if (ph == 0) {
    println("not found");
} else {
    println_int(vec_len(ph));   # 4 phonemes: HH AH0 L OW1
}

# Extend with an application-specific pronunciation (user overlay wins).
var agnos = vec_new();
vec_push(agnos, SVARA_PH_VOWEL_ASH);
vec_push(agnos, SVARA_PH_PLOSIVE_G);
vec_push(agnos, SVARA_PH_NASAL_N);
vec_push(agnos, SVARA_PH_VOWEL_O);
vec_push(agnos, SVARA_PH_FRIC_S);
shbdk_dict_insert_user(d, "agnos", agnos);

# Import CMUdict text; export JSON / binary.
var parsed = shbdk_parse_cmudict("cat  K AE1 T\ndog  D AO1 G\n");
var json = shbdk_to_json(parsed);
```

See [`docs/guides/getting-started.md`](docs/guides/getting-started.md) and
[`docs/guides/usage.md`](docs/guides/usage.md) for worked examples across all
formats and operations.

## Consuming the distlib

Downstream AGNOS components (shabda, dhvani, vansh, hoosh) pull the concatenated bundle
`dist/shabdakosh.cyr` and its `dist/shabdakosh.deps` sidecar rather than
rebuilding from `src/`. Point `cyrius deps` at it as a path/git dependency; the
sidecar leaves the required stdlib folds in scope. The bundle's module order is
the `[lib].modules` list in [`cyrius.cyml`](cyrius.cyml).

See [`docs/guides/consuming-the-distlib.md`](docs/guides/consuming-the-distlib.md)
for a complete, runnable consumer example (declare the dep → `cyrius deps` →
include the svara/varna chain + bundle → call `shbdk_dict_english()`).

## Module Overview

Include order from `src/main.cyr` (modules never include each other — the entry
orders them; stdlib + svara/varna auto-resolve from `cyrius.cyml`):

```text
src/
├── error.cyr                    sakshi errors, shbdk_last_error, Unicode text primitives
├── arpabet.cyr                  ARPABET <-> svara SVARA_PH_* phonemes (with stress)
├── ipa.cyr                      IPA <-> phoneme (all 100); parse_ipa_word / phonemes_to_ipa
├── notation.cyr                 unified ARPABET / IPA / X-SAMPA render + parse
└── dictionary/
    ├── entry.cyr                DictEntry, Pronunciation, Region
    ├── morphology.cyr           Morpheme / Decomposition tags
    ├── syllable.cyr             syllabify() via Maximal Onset Principle
    ├── _cmudict_data.cyr        generated base-dictionary data (single module)
    ├── cmudict.cyr              loads the data into a hashmap
    ├── mod.cyr                  PronunciationDict core: new/english/lookup/insert_user/merge/diff/...
    ├── coverage.cyr             text-corpus coverage analysis
    ├── stream.cyr              zero-alloc streaming word->phoneme lookup
    ├── trie.cyr                 O(k) prefix search / autocomplete
    ├── heteronym.cyr            context-aware heteronym resolution
    ├── g2p.cyr                  FallbackDict + FstModel G2P chain (fnptr dispatch)
    ├── phf.cyr                  the perfect hash's hash, slot math and codec
    ├── _static_phf_data.cyr     generated perfect-hash table over the base dictionary
    ├── static_dict.cyr          static dictionary lookups through the perfect hash
    ├── lazy.cyr                 LazyDict — mmap-backed binary loading
    ├── detect.cyr              script / language detection
    ├── validate.cyr            varna inventory + phonotactics validation
    └── format/
        ├── mod.cyr             CMUdict / IPA text codecs
        ├── json.cyr            JSON via the bayan DOM
        ├── records.cyr         JSON codec + equality for every other record type
        ├── pls.cyr             W3C PLS XML
        ├── ssml.cyr            SSML <phoneme> tags
        └── binary.cyr          compact hand-rolled binary format
src/wasm.cyr                     WasmDict binding surface
```

See [`docs/architecture/`](docs/architecture/) for non-obvious constraints and
[`docs/adr/`](docs/adr/) for the port decisions.

## Consumers

- [shabda](https://github.com/MacCracken/shabda) — G2P engine (dictionary lookup + rules fallback)
- [dhvani](https://github.com/MacCracken/dhvani) — audio engine
- [vansh](https://github.com/MacCracken/vansh) — voice AI shell
- [hoosh](https://github.com/MacCracken/hoosh) — LLM gateway (through shabda)

## License

GPL-3.0-only

The English word list comes from the
[CMU Pronouncing Dictionary](https://github.com/cmusphinx/cmudict), Copyright (C) 1993-2015
Carnegie Mellon University. Its notice is in [LICENSE-CMUDICT](LICENSE-CMUDICT) and in the bundle, and
its licence asks for it wherever the words go: a program that links shabdakosh must carry the text in
its own documentation.
