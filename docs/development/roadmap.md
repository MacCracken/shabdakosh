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

### 1. Add the CMU dictionary's copyright notice

**Wrong today.** The word list comes from the CMU Pronouncing Dictionary. [Its
licence](https://raw.githubusercontent.com/cmusphinx/cmudict/master/LICENSE) allows use and change
on two conditions: source copies keep the copyright notice, the conditions and the disclaimer, and
binary copies carry them in their documentation. `data/cmudict-5k.txt` says "Derived from CMU
Pronouncing Dictionary", but the name Carnegie Mellon and the licence text appear in no other file
of this repository, nor anywhere in shabda, vansh, hoosh or dhvani, which take the word list from
here. This is a plain reading of a short licence, not legal advice.

**Approach.** Put the exact text in a file of its own at the root, and in the header of
`data/cmudict-5k.txt`. Have `programs/gen_cmudict.cyr` write it as comments at the top of
`_cmudict_data.cyr` and `_static_phf_data.cyr`. `cyrius distlib` keeps comments, so it then travels
inside `dist/shabdakosh.cyr` into every consumer. Name the file in the README's licence section. A
finished program does not show the comments, so tell shabda, vansh, hoosh and dhvani to carry the
text in their own documentation.

**First step.** Copy the LICENSE file from the link above, unchanged ("Copyright (C) 1993-2015
Carnegie Mellon University"), and add it to what the generator writes.

**Done when** a search of `dist/shabdakosh.cyr` for "Carnegie Mellon" finds the notice, CI fails
when it does not, and the regenerated modules differ from today's only in the comments.

### 2. Grow the word list by how often words are used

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
`_cmudict_data.cyr` goes from 324 KB to about 630 KB, under the 1 MB that `cyrius distlib` reads of
one module. The bundle goes from 702 KB to about 1.06 MB, and the hash table, 56 KB today, doubles.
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

**Needs** the copyright notice first. Tell shabda when it ships: its measurements start again from
the new list. **Tried:** the list was cut to 10,617 words in the Rust original, and at 283 KB the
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
- **A lookup that takes an Allocator.** shabda has asked for it. Waits for the next release that
  changes `src/dictionary/mod.cyr`. shabda keeps a copy of the lookup, `_shabda_dict_entry_a`,
  because `shbdk_dict_lookup_entry` allocates its key on the default heap. Done when shabda can drop
  the copy.

## Gated on something outside this repository

- **varna's English inventory lacks four phonemes**: the NURSE vowel `ɜ` (or `ɜː`) and the
  diphthongs `aɪ`, `aʊ`, `ɔɪ`. They are the whole of `validate()`'s remaining 3,113 flags on the
  English dictionary ([note 001](../architecture/001-phoneme-ipa-bridge-and-validation.md)).
  This is varna's data to add. **Filed upstream** (2026-11-17) as varna
  `docs/development/issues/2026-11-17-english-inventory-lacks-nurse-and-three-diphthongs.md`, with a
  repro. When varna ships the fix: bump `[deps.varna]`, add `ɜ` ↔ `ɝ` to
  `_shbdk_inventory_has_normalized` if varna spells NURSE `ɝ`, and re-measure (expected: 0 flags).
- **varna's script data.** Both filed upstream (2026-11-17), each with a repro:
  - **Script ranges cover part of each Unicode script**
    (varna `docs/development/issues/2026-11-17-script-ranges-cover-part-of-each-unicode-script.md`).
    Measured against Unicode 17.0 `Scripts.txt`: Latin has 450 of 1,492 code points, so Vietnamese
    (`1E00–1EFF`), IPA (`0250–02B8`) and fullwidth letters detect as no script, while `×` / `÷`
    count as Latin. Han misses 33,047, Kana its halfwidth forms, and Arabic, Cyrillic, Greek and
    Egyptian hundreds each. The proposal is to generate the ranges from `Scripts.txt` +
    `ScriptExtensions.txt`.
  - **Japanese is registered with Kana only**
    (varna `docs/development/issues/2026-11-17-japanese-registry-lists-only-kana.md`). A kanji word
    never hints `ja`. Also, varna's `Kana` holds Hiragana, where ISO 15924 `Kana` is Katakana only.
  - When varna ships either: bump `[deps.varna]` and add `detect.tcyr` cases for the words in the
    issues (`ở`, `ʃə`, `ＡＢＣ`, `ｶﾀｶﾅ`, `×`; `日本`, `人々`, `ひらがな`).
- **Nasal vowels.** svara has no nasalised-vowel phonemes, so the IPA reader keeps a nasal vowel's
  base vowel and drops the tilde (`ĩ` reads as `i`). A phoneme for each would be svara's to add.
- **`lazy_open`'s blob fallback is not exercised on Linux**, where mmap always succeeds. Opening a
  directory bails earlier (`xlseek` gives EINVAL), so reaching the branch needs an AGNOS run. The
  contract it must keep (`lazy_open` and `load_binary_file` decode a file to the same dictionary)
  is tested.
- **Lighter bundles for dictionary-only consumers.** A cross-crate question with two parts:
  - **bayan**: shabdakosh folds the 995 KB `bayan` monolith (with 353 KB of unicode tables at
    cyrius 6.7.18), where `dist/bayan-json.cyr` would do. shabda folds the monolith too, and a
    consumer must not hold both, so it is a stack decision, not a pin bump. varna 2.6.0's
    optional JSON support already uses `bayan-json`. (Since 3.1.3 the text layer uses the unicode
    casefold and category tables the monolith carries, so a lighter bundle would need those too.)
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

## Small corrections to make

- `README.md`: the badge says 3.0.0, and the opening says "v3.0.0 is a full-parity CYRIUS port". The
  release is 3.2.0.
- `docs/development/state.md`, "Fuzzing": two parity breaks are "tolerated with a comment (roadmap,
  *Open decisions* 2 and 3)". Both were settled in 3.1.3, and `fuzz/parsers.fcyr` tolerates nothing
  now.
- `CLAUDE.md` calls this file "milestones". It holds open work.
