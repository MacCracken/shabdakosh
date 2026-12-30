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

### 1. A dictionary that needs no loading, and says when its memory is refused

**Wrong today.** `shbdk_dict_english()` crashes when it is refused some of its memory: `shbdk_pronunciation_new`,
`shbdk_dict_entry_new` and `shbdk_dict_new` write to what `alloc` gives them without looking at it. Through shabda's
`shabda_g2p_new`, 189 of 198 refusals tried ended in a fault (2026-12-30). kiran asks for an error, so that a game does not
end over it. And the loading makes 230,000 allocations and takes 14 ms and 16.7 MB (7.0 MB with 10,617 words) in each program that speaks, for 22,985 words
of which it will say a few hundred.

**Approach.** The perfect hash of `static_dict.cyr` finds a word without any of that. What stands in the way is its cache: a
first lookup decodes the entry and keeps it in a global, on the global heap, so two threads may not look words up at
once, and a conversion would no longer take its memory from its caller alone. So:

- `shbdk_static_decode_a(a, word)`: the entry of `word`, decoded into Allocator `a` and kept nowhere. 0 when there is none, and
  an error of its own when `a` refuses.
- shabda asks the engine's dictionary first, which then holds only what the program added, and this second.

**First step.** Measure it: decode the entry of each word of a text anew, against the lookup in the map (77 ns).

**Done when**

- every entry it decodes is the one `shbdk_dict_english()` has, on all 22,985 words;
- a refusal at each of its allocations gives the error, and writes nothing outside its blocks (shabda's
  `tests/refused.tcyr` shows how);
- four threads look words up at once, each into its own arena;
- `shbdk_dict_english()` keeps its result, and ends the process with a line on stderr where it crashes now.

## Waiting

- **A denser packing of the word data.** Waits for a decision to go beyond about 24,500 words: the 22,985
  fill 29 of the 31 pieces that the generator allows. A phoneme is stored as a decimal number and a comma
  ("34,10,43"). One character for each would bring a word's data from 30 bytes to about 20, so 36,000
  words would fit where 24,500 fit now. First step: change the encoder in `gen_cmudict.cyr` and the reader in `cmudict.cyr` together. Done when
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
