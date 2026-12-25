# shabdakosh — Roadmap

> What ships next, in what order, against which gates. Live state is in [`state.md`](state.md),
> shipped work in [`CHANGELOG.md`](../../CHANGELOG.md), and the reasons in [`docs/adr/`](../adr/).
> **Every open item lives here**, and an item leaves this file when it ships.

**Build and test:** `cyrius deps`, `cyrius build src/main.cyr build/shabdakosh`,
`cyrius test tests`, `cyrius fuzz`, `cyrius bench`, `cyrius distlib`. After a change to `data/`:
`cyrius build programs/gen_cmudict.cyr build/gen_cmudict && ./build/gen_cmudict`.

**Rules a change must meet.** `CLAUDE.md` has them. The one that shapes this list: accuracy decides
whether a result is right, not the Rust original ([ADR
005](../adr/005-accuracy-over-rust-parity.md)).

Older texts name two milestones that stood here: **M2**, the perfect-hash static dictionary, is in
the CHANGELOG under 3.1.2, and **M3**, the retirement of `rust-old/`, under 3.1.3 and 3.1.4.

## Start here

### 1. Grow the word list by how often words are used

**Wrong today.** The list has 10,617 words. "heard", "himself", "nothing", "eyes", "better" and
"together" are not among them. On 15 public-domain books, 1.93 million running words, it covers
80.5 %; the full CMU dictionary covers 98.1 % (2026-12-22). shabda has to guess the rest from their
spelling and is wrong about half the time, so about one spoken word in fifteen has a wrong sound.

**Approach.** Take pronunciations only from [the CMU
dictionary](https://raw.githubusercontent.com/cmusphinx/cmudict/master/cmudict.dict) (126,052
different words), and add the most frequent missing words. Count them in public-domain texts, so
that no frequency list with a licence of its own is needed. Leave out rare names, and keep names
that occur in ordinary text. Chosen on half of the books and tested on the other half:

| Words added | Running words covered |
|---|---|
| none | 80.5 % (all 15 books) |
| 2,000 | 91.2 to 92.4 % |
| 5,000 | 93.9 to 94.9 % |
| 10,000 | 95.5 to 96.3 % |

**What it costs.** A word takes about 30 bytes of data and 5 of hash table. With 10,000 more,
`_cmudict_data.cyr` goes from 326 KB to about 630 KB, under the 1 MB that `cyrius distlib` reads of
one module. The bundle goes from 714 KB to about 1.06 MB, and the hash table, 58 KB today, doubles.
Programs grow by about 0.3 MB.

**First step.** A small program beside `gen_cmudict.cyr` that reads word counts and the CMU file,
and prints the additions in the format of `data/`. Begin with the first 2,000 and read through them
by eye.

**Done when**

- coverage of text the words were not chosen from is at least 95 %, which takes about 10,000 words,
  and "heard", "hears", "himself", "eyes" and "nothing" are in;
- no existing entry changes, and the generator still refuses a bad line;
- the time to build the dictionary (8.8 ms today), the lookup time and the size of the bundle are in
  [`docs/benchmarks.md`](../benchmarks.md), before and after;
- the header of `data/cmudict-5k.txt` gives the true number of words and says how they were chosen;
- each consumer (shabda, vansh, hoosh, dhvani) has been built against the new bundle before the
  release.

Tell shabda when it ships: its measurements start again from the new list. **Tried:** the list was cut to 10,617 words in the Rust original, and at 283 KB the
module was over the limit of that time, 256 KB.

## Waiting

- **A denser packing of the word data.** Waits for a decision to go beyond about 25,000 words. A
  phoneme is stored as a decimal number and a comma ("34,10,43"). One character for each would bring
  a word's data from 30 bytes to about 20, so 40,000 words would fit where 25,000 fit now. First
  step: change the encoder in `gen_cmudict.cyr` and the reader in `cmudict.cyr` together. Done when
  a dump of all entries is identical and `_cmudict_data.cyr` is at least 30 % smaller.
- **Stress from IPA, X-SAMPA, PLS and SSML.** Waits for a program that loads such a dictionary for
  speech; shabda's roadmap lists it. The readers drop the marks ˈ and ˌ, so those words have no
  stress and shabda guesses it. CMUdict data has had its stress since 3.2.0.

## Gated on something outside this repository

- **Whether varna's `Kana` keeps Hiragana.** ISO 15924 has `Hira` for Hiragana and `Kana` for
  Katakana alone; varna 2.7.0 holds both in `Kana`, and says in its own list that the question is
  open. `shbdk_detect_script` gives `Kana` for ひらがな, and a test says so, so a change there would
  show here.
- **varna's tables can go with a caller's memory.** varna 2.7.0 keeps its scripts, languages, inventories,
  profiles and word lists in globals and builds each at its first use, with `alloc`. When that first use
  falls in an allocation scope (`alloc_push`) whose arena is then reset, the global points at memory that
  something else owns: `script_all_codes()` answered with 21 codes, and after the reset with a length of
  6510615555426900570 (2026-12-25). Since 3.3.0 this crate calls varna through `_shbdk_varna0` and
  `_shbdk_varna1` (`src/error.cyr`), which send that `alloc` to the global heap, and `tests/scope.tcyr`
  holds it. They cannot help a program that calls varna itself, a first call with all 16 scopes open, or
  any call after `alloc_reset()`: varna's tables in static storage would, and the two functions could go.
- **Nasal vowels.** svara has no nasalised-vowel phonemes, so the IPA reader keeps a nasal vowel's
  base vowel and drops the tilde (`ĩ` reads as `i`). A phoneme for each would be svara's to add.
- **Lighter bundles for dictionary-only consumers.** A cross-crate question with two parts:
  - **bayan**: shabdakosh folds the 750 KB `bayan` monolith (cyrius 6.7.24), where bayan's own
    `dist/bayan-json.cyr` would do. shabda folds the monolith too, svara 3.15.0's sidecar asks for it, and a
    consumer must not hold both, so it is a stack decision, not a pin bump. The Unicode tables are
    no longer part of it: bayan dropped them at cyrius 6.7.19, and shabdakosh lists the three it
    reads.
  - **svara**: shabdakosh uses only svara's `SVARA_PH_*` ordinals and its phoneme classes, but folds
    the whole synthesis bundle. A phoneme-only svara sub-bundle would be svara's to ship.

## Looked at and not worth it

- **Other dictionaries**, WikiPron for one: other phoneme sets, share-alike or unclear licences, and
  the CMU list already has almost every common word that is missing.
- **All 126,052 CMU words in the bundle:** about 3.8 MB of source for each consumer, and the last
  100,000 add under 2 % of running text. A consumer that wants them can load them from a file in the
  binary format.
- **A ready-made list of word frequencies:** many forbid reuse, and counting public-domain text
  gives the same order.

## By design (not gaps)

- **JSON is bayan, and phonemes serialize as `SVARA_PH_*` ints**, not the Rust crate's enum
  strings. Valid, standard JSON in the CYRIUS-native schema; no AGNOS consumer wants the old one.
  ([ADR 004](../adr/004-cyrius-port-decisions.md))
- **Binary is the CYRIUS format** (hand-rolled, replacing postcard), reusing the `SHBD` magic and
  version 1; version 2 (3.2.0) adds lexical stress and is written only when a dictionary has it.
  There are no Rust `.bin` blobs in the AGNOS world; the decoder is bounds-checked either way.
  (ADR 004)
- **`detect.cyr` keeps its own insertion sort** rather than the keystone's `_shbdk_msort`: it sorts
  a handful of language codes, and the module is self-contained so its suite links without the
  dictionary tier.
- **`bench` is in `[deps].stdlib`**: `cyrius bench` resolves `bench_*` from the project stdlib list.
  It does not reach the shipped bundle, which is built from `[lib].modules`.

- **Inputs are NUL-terminated cstrings.** A byte 0 ends a word or a text, where a Rust `&str`
  could hold one. Every public text input is a cstr by the port's calling convention.
- **ARPABET is an English phoneme set.** A phoneme with no ARPABET symbol is left out of a CMUdict
  export (and a pronunciation with none at all is refused), and ARPABET marks no vowel length, so
  /i/ and /iː/ both write `IY1`.

## Out of scope

- **C FFI** (`ffi.rs`) — dropped as redundant: CYRIUS interops with C directly, so a dedicated FFI
  shim buys nothing, and there are no C-ABI consumers today. A backdoor exists to add one if needed.
- **The `shabdakosh-cli` binary and the criterion harness** — removed at 3.0.0. Every CLI
  subcommand maps onto library calls (import / export: the `shbdk_load_*` / `shbdk_parse_*` and
  `shbdk_to_*` / `shbdk_save_*` functions; `merge`, `diff`, `coverage`, `info`: their `shbdk_dict_*`
  functions), and the benches are `benches/hotpath.bcyr`.
