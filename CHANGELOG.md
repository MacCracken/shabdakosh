# Changelog

## [3.5.0] — 2026-12-30

**Look a word up without loading the dictionary, into memory of your own.** A program that speaks English through shabda took
20.0 MB, most of it for 22,985 loaded words. With shabda 3.6.0, which uses this, it takes 5.7 MB and starts 30 ms sooner.

- Two functions and one error are added. No signature changes, and no word reads differently: the whole dictionary written
  as JSON is the same to the byte.
- **1,843 assertions / 31 suites** (1,787 / 30).

### Added

- **`shbdk_static_lookup_entry_a(a, word, out_entry)`** decodes the entry of one word from the packed data into Allocator `a`. It
  is one block of about 200 bytes, it is the caller's, and nothing is kept. So threads can look words up at once, which
  `shbdk_static_lookup_entry` does not allow, because it keeps what it decodes. When `a` refuses, it returns
  `shbdk_err_out_of_memory()`. A word that is not there takes no memory, and is no error.
- **`shbdk_static_has(word)`** says whether a word is there, without any memory.
- **`shbdk_err_out_of_memory()`.**

### Changed

- **`shbdk_dict_english()` takes 8.6 MB, from 16.7, and about two thirds of the time.** The entry of a word is one block, with
  its key, where it was ten or more, each with room for 16 phonemes. Its vecs can still be pushed to.
- **A dictionary whose memory is refused ends the process** with a line on stderr and status 1, as the stdlib's containers do.
  It crashed: `shbdk_dict_english`, `shbdk_dict_new`, `shbdk_dict_from_entries` and the constructors of entries and
  pronunciations wrote to address 0.
- A static lookup of a word with accents takes no memory from the heap any more.

### Performance

Five runs of 3.4.0 and 3.5.0 in turn, on a busy machine: compare the columns, not the machine.

| | 3.4.0 | 3.5.0 |
|---|---:|---:|
| building the dictionary | 17.8 ms | 12.0 ms |
| its memory | 16.7 MB | 8.6 MB |
| dictionary lookup, hit | 89 ns | 82 ns |
| static lookup, hit | 87 ns | 83 ns |
| binary serialize | 19.2 ms | 12.9 ms |

On the same busy machine, "together" is looked up into an arena in 610 ns, and `shbdk_static_has` answers in 215 ns.

## [3.4.0] — 2026-12-30

**More than twice as many words.** The built-in dictionary has 22,985 words, 10,617 before. "heard", "himself", "eyes"
and "nothing" were missing, and shabda had to guess them. On 31 texts that had no part in the choice, the dictionary now
has 96.0 % of the running words (78.5 % before), and shabda 3.3.0 says 1.3 % of them with a wrong sound (7.9 % before).

⚠ **Nothing a consumer calls has changed, but every program grows by about 0.43 MB,** and the bundle from 714 KB to
1.15 MB. No earlier word reads differently.

**1,787 assertions / 30 suites** (1,758 / 29 in 3.3.0).

### Added

- **12,368 words.** 11,999 are the most used of the missing ones, counted in 52 public-domain texts by 43 authors: older
  novels, stories of the 1950s, presidents' addresses up to 2008, popular science, cookbooks, NIST's guidelines for
  signing in. 369 were put in by hand, because such texts are too old or too bookish for them: "smartphone",
  "restart", "kilobytes", "twelfth", "pasta".
  - The pronunciations are the CMU dictionary's. Where it lists several, the one that begins like our own base word is
    taken ("caused" like "cause"), or the more common reading ("their lives").
  - 75 are ours, in `data/word-choices.txt`: words the CMU dictionary lacks ("podcasts", "authenticator") and slips in it
    ("tramps" ended in z, "synapse" had no n, "falling" had another vowel than "fall").
  - 4,706 different words that shabda said wrong in those 31 texts are right now, and none went wrong.
- **`programs/pick_words.cyr`,** which counts texts, prints the words to add next, and measures how much of a text the
  dictionary has. [The guide](docs/guides/growing-the-word-list.md) has the texts and the procedure.
- **`tests/word_list.tcyr`:** the most used words, days, months, numbers, ordinals and units are there, and words are said
  like the ones they come from.

### Performance

Three runs of each in turn, on a quiet Ryzen 7 5800H. A lookup takes the same time. What goes through the whole dictionary
takes 2.2 to 2.5 times as long, for 2.2 times the words.

| | 3.3.0 | 3.4.0 |
|---|---:|---:|
| dictionary lookup, hit | 77 ns | 76 ns |
| static lookup, hit | 72 ns | 73 ns |
| first static lookup | 23.0 µs | 35.3 µs |
| building the dictionary | 5.75 ms | 14.08 ms |
| `to_json` | 23.5 ms | 54.1 ms |

The static dictionary's cache, which the first hit allocates, takes 184 KB (85 KB before).

## [3.3.0] — 2026-12-24

**The CMU dictionary's notice, whole scripts, and cyrius 6.7.24.** The word list now carries the notice
its licence asks for. Validation finds nothing wrong with the built-in English dictionary, script
detection knows the whole of each script, and what the library keeps between calls no longer goes with a
caller's memory. The move of the toolchain and of svara and varna made most of it possible.

⚠ **A consumer needs cyrius 6.7.23 or newer** (6.7.2 before), svara 3.15.0 and varna 2.7.0. svara brings
hisab 3.6.0, naad 2.3.6 and goonj 2.4.0. Move them in one step. **Some answers differ from 3.2.0**: they
are under *Changed*.

**1,758 assertions / 29 suites** (1,525 / 28 in 3.2.0; the 1,553 written there counted each suite's
summary line too).

### Fixed

- **The CMU Pronouncing Dictionary's copyright notice is here.** The word list comes from that dictionary,
  whose licence asks for its notice, conditions and disclaimer in every copy of the source and in the
  documentation of every binary. No release so far carried them.
  - `LICENSE-CMUDICT` is the published text, unchanged. The header of `data/cmudict-5k.txt` repeats it.
  - `gen_cmudict` writes it at the top of `_cmudict_data.cyr` and `_static_phf_data.cyr`, and refuses to run
    without it, so `dist/shabdakosh.cyr` carries it to every consumer. It takes 3.9 KB of comments there.
  - A release publishes the file beside the program.

  **For consumers:** a program that links shabdakosh must carry the text in its own documentation.
- **What the library keeps between calls no longer lies in the caller's memory.** A program can send
  `alloc` to an arena of its own (`alloc_push`, cyrius 6.7.19) and take the arena back. If the first call
  into the library fell in that time, the next one read whatever had been written there since:
  - `shbdk_last_error()` gave other text, and so it did after an `alloc_reset()`. The reason is in static
    storage now, and the function returns a copy, which a later failure does not change. A reason longer
    than 4,349 bytes is cut and ends in `...`.
  - `shbdk_static_lookup` and `shbdk_static_dict` kept their entries in the arena and ended in a segmentation
    fault. They keep them on the global heap, whatever scope is open. After `alloc_reset()`,
    `shbdk_static_reset()` is still needed.
  - The IPA symbol table was at risk on AGNOS alone, where it came from `alloc`. It is static storage on
    every system.
  - `shbdk_detect_script`, `shbdk_detect_language_hint`, `shbdk_dict_validate`,
    `shbdk_dict_validate_phonotactics` and the Spanish, Hindi and German dictionaries ended in a segmentation
    fault. They read tables that varna builds at the first call that needs one, and the validators and
    dictionaries need others for each language. These functions now have varna build them on the global heap,
    and what they return is still allocated in the caller's scope.
  - Three cases remain, and are varna's to repair: a program that asks varna for a table itself
    (`phoneme_spanish()`) in a scope, a first call made with all 16 scopes open that the stdlib allows, and
    any of these calls after `alloc_reset()`. [The guide](docs/guides/usage.md) says what to do.
- **`to_json`, `to_pls` and the record codecs return 0 for a string that is not UTF-8**, with the reason, as
  the CMUdict, IPA and binary writers did. They wrote it, and no reader takes such a file: the PLS reader
  since 3.1.3, the JSON reader from this release on.
- **A capital sigma after a cased character that is not a letter** is lowercased as Unicode says, ⅧΣ to ⅷς
  (it was ⅷσ), and Greek's raised dot (U+0387) no longer ends a word. The rule used a guess at two Unicode
  properties, wrong for 173 characters. They come from the stdlib now.
- **LICENSE says "version 3 of the License only"**, as the manifest and the README do. It offered "any later
  version".

### Changed (output differs from 3.2.0)

- **`shbdk_dict_validate` on the built-in English dictionary flags no word.** It flagged 3,113 of 10,617,
  because varna's English inventory lacked the NURSE vowel and the diphthongs `aɪ`, `aʊ`, `ɔɪ`. varna 2.7.0 has
  all four. It spells NURSE `ɝ`, so membership now takes `ɜ`, `ɝ` and `ɚ` for one vowel, as the IPA reader
  does.
- **`shbdk_detect_script` finds more words' scripts**, since varna's ranges are now Unicode's own:
  Vietnamese `ở`, IPA `ʃə`, fullwidth `ＡＢＣ`, halfwidth `ｶﾀｶﾅ`. The signs `×` and `÷` are no longer Latin.
  - A mark that several scripts share has no vote: `中、` is Han, though Unicode lists the comma for kana,
    Hangul and Bopomofo too. A text of such marks alone, `・` or `।`, has no script.
- **`shbdk_detect_language_hint` gives `ja`, `ko`, `lzh` and `zh` for a word in Han characters**, `lzh` and `zh`
  before: varna lists Japanese and Korean with Han now.
- **The JSON readers take strict JSON only** (bayan 1.11.7, from 1.11.1). A raw control character in a string,
  a byte that is not UTF-8 and a number past every float, such as `1e400`, refuse the document. So does `-0`
  where an integer is due, such as a phoneme or a stress value: it is read as a float now. What
  `shbdk_to_json` wrote still loads, unless a word or the language was not UTF-8. The reason now says what is
  wrong and where: `JSON parse error: not valid JSON: control character in string at byte 14`.
- **The JSON readers take an integer that needs more than 63 bits**, such as 18446744073709551615 or
  -9223372036854775809, which 3.2.0 refused wherever it stood. In a field that shabdakosh does not read it is
  ignored like any other value. As a confidence it is read as the nearest float, and as a frequency, a
  phoneme or a stress value it is refused, now with the entry named.
- **A frequency's last digit can differ in CMUdict text**: 1/7 is written 0.14285714285714285, and was
  0.14285714285714284. The stdlib prints the exact value since cyrius 6.7.23. Both texts read back as the same
  number. Exports of the built-in dictionary are byte for byte those of 3.2.0, in every format.

### Performance

- **A dictionary lookup allocates nothing.** `shbdk_dict_lookup_entry`, and every lookup built on it, took
  16 bytes from the heap for each word, and a lowercase copy for a word with capitals. Nothing gave them back.
  A word of more than 254 bytes with capitals still takes the copy.
- **Every benchmark is faster than 3.2.0 on cyrius 6.7.18**, most of it the compiler's and the stdlib's doing.
  A run's mean, best of ten alternating runs of each, on a machine busy with other work: a dictionary lookup
  353 → 188 ns, a miss 403 → 216 ns, a static lookup 261 → 170 ns, building the English dictionary
  22.6 → 13.8 ms, `to_json` 128 → 70 ms, reading the binary format 26.2 → 16.3 ms.
  [`docs/benchmarks.md`](docs/benchmarks.md) has all sixteen.
- The default build of `src/main.cyr` is 4.38 MB, and was 5.45 MB on cyrius 6.7.18. With `CYRIUS_DCE=1` it is
  0.67 MB, and was 1.45 MB.

### Added

- **`scripts/check-cmudict-notice.sh`**, a CI step: it fails when `LICENSE-CMUDICT` is not the published text, or
  when the data, a generated module or the bundle does not hold it whole.
- **`tests/scope.tcyr`**: what the library keeps between calls, and what it has varna keep, with an allocation
  scope opened and closed around the call that made it. `tests/lazy.tcyr` now runs on Linux too the path that
  `shbdk_lazy_open` takes when a file cannot be mapped, which only AGNOS took before: it lowers the process's
  memory limit.

### Toolchain and dependencies

- cyrius 6.7.18 → 6.7.24, svara 3.14.0 → 3.15.0, varna 2.6.0 → 2.7.0. svara's phoneme numbers are the same.
- `cyrius.cyml` lists `unicode/casefold`, `unicode/categories` and `unicode/properties`: bayan stopped carrying
  the first two at cyrius 6.7.19. A consumer needs no change for it, because the bundle's sidecar asks for
  them.
- CI downloads the cyrius installer to a file, with retries, and then runs it.

## [3.2.0] — 2026-11-17

**Lexical stress.** CMUdict marks every vowel 0 (unstressed), 1 (primary) or 2 (secondary).
shabdakosh read the digits and dropped them, so a dictionary could not say where a word's stress
falls, and every CMUdict export gave every vowel a 1. Pronunciations now keep the stress, the
built-in dictionary has it for all 10,617 words, and every codec that can hold it carries it. The
API change is additive; the binary format gains a version 2. Asked for by shabda, whose English
stress came from heuristics even for dictionary words.

**1,553 assertions / 28 suites** (1,426 in 3.1.4).

### Added

- **A pronunciation's stress**, one value per phoneme as CMUdict numbers it:
  `SHBDK_STRESS_UNSTRESSED` (0), `_PRIMARY` (1), `_SECONDARY` (2), and `SHBDK_STRESS_NONE` (-1)
  for a phoneme with no stress of its own, a consonant.
  - `shbdk_pronunciation_stress(p)` gives the vec, or 0 when the stress is not known.
  - `shbdk_pronunciation_has_stress(p)`, and `shbdk_pronunciation_stress_at(p, i)` (`_NONE` when
    unknown or out of range).
  - `shbdk_pronunciation_with_stress(p, stress)` copies the vec. It stores only valid stress, the
    test being `shbdk_stress_is_valid(stress, n)`: exactly one value from -1 to 2 per phoneme.
  - Stress whose length no longer matches the phonemes reads as unknown. The phoneme vec belongs
    to the pronunciation, so a caller that changes it afterwards gets no stress back, never a read
    past the end.
  - `shbdk_phoneme_takes_stress(ph)` is 1 for the 17 ARPABET vowels, the phonemes CMUdict writes
    with a digit.
  - `ShbdkPronunciation` grows from 24 to 32 bytes; offset 24 holds the stress.
- **The built-in dictionary has CMUdict's stress for every word.** For example, *record* is
  R EH1 K ER0 D (the noun) and R IH0 K AO1 R D (the verb), and *photograph* is
  F OW1 T AH0 G R AE2 F.
  - The packed data gains a `!ddd` segment holding one digit per vowel, in order, so
    `_cmudict_data.cyr` grows from 285 KB to 324 KB. It is still one module, under distlib's
    1 MB cap.
  - Checked against `data/cmudict-5k.txt` parsed fresh: all 10,617 built-in entries are equal,
    stress included, and come back unchanged through the binary, JSON and CMUdict round trips.
- **Binary format version 2.** After the region, each pronunciation has a stress flag, followed
  by one byte per phoneme (the stress + 1).
  - Version 2 is written only when some pronunciation has stress. A dictionary without any gives
    the same version-1 bytes as 3.1.4, which older readers still load.
  - The reader takes version 1 and version 2. It refuses, with the reason, a stress byte over 3
    or a flag that is not 0 or 1.
- **JSON `"stress"`**: an optional array on each pronunciation, written when the stress is known.
  - The reader requires one integer from -1 to 2 per phoneme and gives the reason when it refuses.
  - `null` means no stress.
  - The pronunciation record codec (`shbdk_pronunciation_to_json` / `_from_json`) carries it too.

### Changed (output differs from 3.1.4)

- **`shbdk_to_cmudict` writes the stored digits.** It wrote 1 on every vowel (0 on schwa), so
  *photograph* exported as F OW1 T AH0 G R AE1 F, *record* as R EH1 K ER1 D, and a CMUdict round
  trip lost the stress.
  - A pronunciation without stress still writes 1.
  - It refuses, with the reason, stress that would not read back: a stressed schwa (AH1 is /ʌ/),
    an unstressed /ʌ/ (AH0 is schwa), or stress on a consonant.
  - A phoneme with no ARPABET symbol is still left out, now together with its stress.
- **`shbdk_parse_cmudict` keeps the digits.**
  - A digit on a consonant (`Y1`) is dropped. It read as Y in 3.1.4 too, and a consonant has no
    stress.
  - A line with no digit gives a pronunciation without stress.
- **`shbdk_pronunciation_eq` compares stress**, and so do `shbdk_dict_entry_eq` and the dictionary
  diff. Known stress differs from unknown stress, and AE1 from AE2. `shbdk_pronunciation_clone`
  copies the stress.
- **`programs/gen_cmudict.cyr` refuses a vowel without a digit and a digit on a consonant**, giving
  the line number. The packed form hands the digits to the vowels in order, so both would
  misplace them.
- **The fuzz seeds have words with all three digits**, and the tokens have a `"stress"` array, `AH2`
  and `ER0`. The digest is now `-7288571526447291009` (the same under `--poison` and `--bounds`).
  The new seeds caught the `Y1` case above before release.

### Not carried

- **IPA, X-SAMPA, PLS and SSML have no stress yet.** IPA marks it once per syllable, before the
  onset (ˈ ˌ), so placing it on a vowel needs syllabification on both read and write. These
  readers give pronunciations without stress, as before, and these writers ignore it.

### Performance

These are medians of 8 alternated rounds against a build of 3.1.4. Lookups are unchanged.
Whole-dictionary work pays for the extra data.

| Benchmark | 3.1.4 | 3.2.0 | |
|---|---:|---:|---:|
| static lookup hit | 115 ns | 114 ns | -0.9% |
| dict lookup hit | 148 ns | 156 ns | +4.7% |
| dict english construction | 8.15 ms | 10.2 ms | +25.6% |
| binary serialize | 6.75 ms | 7.61 ms | +12.7% |
| binary deserialize | 7.76 ms | 9.13 ms | +17.8% |
| to_cmudict | 12.9 ms | 14.4 ms | +12.3% |
| to_json | 34.3 ms | 48.4 ms | +41.3% |

- Building the English map decodes 10,640 stress vecs, one for each pronunciation. With the stress
  segment skipped, the build was +6% (the larger data alone).
- `to_json` writes 69,421 more values, one per phoneme, in 10,640 `"stress"` arrays.
- Three changes made before release cut these costs:
  - the vowel test is three comparisons, written out in the decoder;
  - the CMUdict writer looks each symbol up once;
  - the binary writer picks its version during the sizing pass.
- `dict lookup miss` runs no changed code. It measured +18% here, but in a second session 3.1.4
  alone ranged 165–332 ns, which covers the gap.

## [3.1.4] — 2026-11-17

Roadmap M3 step 3: the Rust original leaves the tree, plus one detection fix. Three varna data gaps
are filed upstream.

### Removed

- **`rust-old/`**, the Rust crate the port was made from (39 files). Nothing built from it or
  depended on it. Its capabilities are all ported, its 53 integration tests are
  `tests/integration.tcyr`, and its unit tests are carried in the module suites. It lives on at tag
  **`3.1.3`**: `git show 3.1.3:rust-old/<path>`.

### Changed

- Every reference to it now points at the tag. Source, test and bench headers cite
  `3.1.3:rust-old/<path>`, and CLAUDE.md, CONTRIBUTING, ADR 004 / 005, the architecture notes and
  the guides say where it is. CLAUDE.md's rule "do not modify `rust-old/`" becomes "do not
  restore it".
- **`shbdk_detect_script` reports the kana or Hangul script for a word that mixes it with Han.** Han is
  shared by Chinese, Japanese and Korean, while kana writes only Japanese and Hangul only Korean;
  ISO 15924 calls such writing `Jpan` and `Kore`. The plain majority vote (the Rust's) made ひら漢字
  (two kana, two kanji) Han, so its language hints were Chinese only. It is now `Kana`, hinting `ja`,
  and 韓國語는 is `Hang`. A word of Han alone is still `Hani`.

### Filed upstream

varna, each in `docs/development/issues/` with a repro that exits 1 on varna 2.6.0:

- `2026-11-17-english-inventory-lacks-nurse-and-three-diphthongs.md`: the cause of all 3,113 English
  `validate()` flags.
- `2026-11-17-script-ranges-cover-part-of-each-unicode-script.md`: measured against Unicode 17.0.
  Latin has 450 of 1,492 code points, and Han misses 33,047.
- `2026-11-17-japanese-registry-lists-only-kana.md`: a kanji word never hints `ja`.

## [3.1.3] — 2026-11-17

Roadmap M3, the final sweep against `rust-old/`, run on a new footing: **`rust-old/` is the list
of capabilities the port must have, and accuracy — not "matches what Rust did" — decides whether a
result is right** ([ADR 005](docs/adr/005-accuracy-over-rust-parity.md)). Seven parallel reviews
ran the same inputs through a built copy of the Rust crate and through the port. They found the
Rust capabilities the port lacked, the port's own defects, and the places where both were wrong.
Every one is fixed below, including the five *Open decisions* the roadmap held back because Rust
behaved the same way.

**1,426 assertions / 28 suites** (997 / 26 in 3.1.2). The new suites are `integration.tcyr`, all 53
Rust integration tests one for one, and `records.tcyr`. Several outputs change, deliberately and
for accuracy (see *Changed*); consumers that parse IPA text or rely on `IY` should read that
section before upgrading.

### Changed (output differs from 3.1.2, deliberately)

- **ARPABET `IY` is the FLEECE vowel /iː/** (`SVARA_PH_VOWEL_LONG_I`). It was `SVARA_PH_VOWEL_E`,
  /e/, which svara synthesises with /e/ formants ("see" was said as "say") and which varna's English
  inventory does not have. 2,306 built-in words change; `english_minimal()`'s *he*, *she* and *we*
  too. `/iː/` and `/i/` write `IY1`. `/e/` writes nothing, since ARPABET has no plain /e/ (`EY` is
  /eɪ/). The generated data is regenerated.
- **The IPA bridge covers every svara phoneme with a symbol: 100, where the Rust covered 46.** The
  extended vowels (y ø œ ɯ ɤ ɨ ʉ) and the uvular, retroflex, pharyngeal, lateral, trill, click,
  ejective and implosive consonants were dropped on export and skipped on parse. So German ç, Hindi
  ɦ and a Spanish trill vanished from lexicons (Hindi नहीं is now [n ə ɦ i]). X-SAMPA covers all 100
  too. The parser is table-driven and also reads the ligatures (ʧ ʤ ʦ ʣ), the tie below (t͜ʃ), ɚ and
  ɫ.
- **IPA affricates are written with their tie bar** (`t͡ʃ`, `d͡ʒ`), the unambiguous IPA and varna's
  spelling. A bare `tʃ` / `dʒ` still reads as the affricate, as 3.1 wrote it. A bare `ts` / `dz` /
  `pf` is a cluster ("cats" is t + s); only the tie bar or a ligature makes it an affricate. **`r` is
  the alveolar trill** in IPA and X-SAMPA, as both define it (it read as the approximant ɹ). Where two
  adjacent symbols would read back as one (`[a, ɪ]` as `aɪ`, `[t, ʃ]` as the affricate), the writer
  puts a syllable break between them (`a.ɪ`).
- **A frequency is 0.0–1.0, enforced.** `shbdk_frequency_is_valid` is new. `with_frequency` stores only
  a valid value, and every reader (CMUdict `@freq`, JSON, binary) refuses an invalid one, so `@freq=inf`,
  `nan`, `5` and `-1` no longer load. As a result:
  - a NaN no longer makes the variant sort non-total (the Rust panicked on one past 20 variants);
  - an exact -1.0 no longer collides with the "no frequency" sentinel (open decision 5);
  - the writers emit the shortest text that reads back exactly, so 1/3 is `0.3333333333333333`, not
    `0.333333`, and 1e-9 is no longer written as `0`. This closes the gated `@freq` precision item.
- **Phonotactic validation is syllable-aware and covers every language varna profiles.** Each
  pronunciation is syllabified and checked by position: onsets, nuclei, codas and syllable
  boundaries, with onset and coda sizes held to the profile. Every run of segments is looked up, so
  one- and three-segment constraints fire. The Rust checked adjacent pairs against onset
  constraints: all 182 violations it reported for the built-in English dictionary were false
  (mid-word `tl` / `dl`), and the dictionary now has 0. English's onset-`ŋ` ban could never fire
  before, and now does. `shbdk_dict_validate_phonotactics` covers en ar zh hi ja es fr de ru ko pt
  sa (open decision 4; it was en / sa / ja), and a regional tag (`pt-BR`) falls back to its language.
- **Inventory validation treats `t͡ʃ` / `tʃ` as one phoneme.** `is_consonant` follows svara's classes,
  so /iː/ and the extended vowels are vowels; the Rust called them consonants. English
  `validate()` flags **3,113** entries (5,468 in 3.1.2). Every remaining flag is /ɜ/, /aɪ/, /aʊ/ or
  /ɔɪ/, which varna's English inventory lacks (open decision 1).
- **`syllabify` is true Maximal Onset, and every svara vowel is a nucleus.** The Rust kept one
  consonant as coda whenever there were two or more, so "astray" split as `əs.tɹeɪ` and "handbag"
  got the onset /db/. Now English onsets apply when every consonant is English, the Sonority
  Sequencing Principle applies otherwise, and ŋ never begins a syllable. "über" has two syllables.
- **ARPABET notation parse reads stress digits** (open decision 2), so `parse(render(v)) == v`. It
  kept only the consonants.
- **Text is Unicode.** Whitespace is Unicode White_Space everywhere it is split or trimmed: notation,
  coverage, and the CMUdict and IPA readers. Lookups, keys and coverage lowercase with Rust's
  `to_lowercase` rules (`"ÜBER"` finds `"über"`; a word-final Σ is ς). Coverage strips Unicode
  punctuation and symbols from token edges and reads `’` / `ʼ` as `'`. Script detection reads
  ill-formed UTF-8 as U+FFFD, in no script; it was read as Latin-1 letters.
- **Readers check what they read and say why they fail.**
  - **CMUdict:** `@freq` is a number by Rust's f32 grammar (`1.2.3`, `1e`, `.e5` loaded as their
    prefix). The word is trimmed after its `(n)` marker is cut (open decision 3: `read (1)` stored
    `"read "`). Only a trailing `(digits)` is a marker, so CMUdict's own `(PAREN` and `;SEMI-COLON`
    are words. An empty word is refused.
  - **JSON:** the schema is checked. It loaded 16 of 40 malformed documents, reading a stray string
    as phoneme 0 and `"frequency":"0.5"` as 0.0. Unknown fields are still ignored.
  - **Binary:** every value is checked, not just every length. A region byte of 7 loaded, then crashed
    `to_cmudict` / `to_json`. Trailing bytes are refused.
  - **PLS / SSML:** a real XML reader replaces substring search. A lexeme keeps every `<grapheme>`;
    `prefer="true"` orders its phonemes; attributes may use either quote and any order. Comments, PIs,
    a DOCTYPE, CDATA and numeric references are read, and malformed XML is an error.
    `ph="</phoneme>kæt"` returned a junk word, and the Rust panicked.
  - **Report JSON:** the validation-report readers check their schema too.
- **Writers refuse what would not load back.** `to_cmudict` / `to_ipa` return 0 for a word with a
  newline, a two-space run, a trailing `(n)` or (IPA) a `/`, or a pronunciation with no ARPABET / IPA
  symbol at all. `to_binary` returns an empty Str for a field over 65,535 or a phoneme outside 0–100:
  a 65,536-byte word made the whole file undecodable, and 65,537 variants wrapped to 1.
- **`gen_cmudict` is as strict as the runtime reader**, and a bad line stops the build with its line
  number, as `build.rs` panicked. It applied annotations by their first letter, dropped unknown
  symbols, skipped malformed lines (their annotations landed on the next entry) and read every `;`
  line as a comment. It now escapes `"` / `\` in words, and the loader reads a word containing `;`.
- **No 8 MB load ceiling** (`SHBDK_MAX_FILE_BYTES` is gone). It made every loader refuse files the
  savers had just written; buffers follow the file.

### Fixed

- **`from_lexicon` took the frequency from the Swadesh *index*** (a concept number), not the frequency
  rank. Every Swadesh word got an invented `1/(1+index)`, and a ranked entry with no index got +inf.
- **Shared buffers.** `insert`, `insert_user` and `from_phonemes` stored the caller's phoneme vec, and
  `promote_prediction` / `promote_if_confident` the model's: a reused buffer rewrote earlier entries.
  `set_language`, `Morpheme` text and the `FstModel` path were stored by reference. All are now copied
  (`shbdk_pronunciation_new` takes the vec over, as the Rust's `new(Vec)` did).
- `diff` compares frequencies by value: 0.0 == -0.0, and a dictionary diffed against itself is empty
  even with a NaN. It compared bits.
- `for_region(SHBDK_REGION_NONE)` returned the first unregioned variant; `with_region` stored any
  value. A null word crashed the G2P and trie entry points. A trie key holding a NUL came back
  truncated. `shbdk_err_name` called a category-only error "ok".
- The fuzz harness's replay mode (`<binary> <target> <case>`) never ran, because `args_init()` was
  missing.

### Added

- **A JSON codec and an equality function for every record type the Rust derived them for**, in the new
  `src/dictionary/format/records.cyr`. It covers Pronunciation, DictEntry, Region, DictDiff,
  MorphemeKind / Morpheme / Decomposition, StressLevel / Syllable, CoverageReport, PrefixTrie (as its
  sorted words), HeteronymContext, G2PResult, LookupSource, FstNotation / FstModel and the error.
  InvalidEntry / PhonotacticViolation also get standalone codecs, and each report type gets an `_eq`.
  `shbdk_pronunciation_eq` and `shbdk_dict_entry_eq` are public.
- **Parse diagnostics**: `shbdk_last_error()` holds the reason for the last failure, the detail the
  Rust carried in `DictParseError(String)`, e.g. `line 3: unknown ARPABET symbol 'XX1'`. Every parse
  and load entry point sets it. `shbdk_clear_error()`.
- `shbdk_dict_clone`, `shbdk_coverage_report_new`, `shbdk_heteronym_context_set_position`,
  `shbdk_phonemes_clone`, `shbdk_static_reset` (for consumers that `alloc_reset()`),
  `shbdk_frequency_text`, and the v0.1 JSON entry shape (`{"cat":[24,7,22]}`, the Rust's
  `EntryCompat::Old`).
- L0 text primitives in `error.cyr`, from the stdlib's Unicode tables, which the bayan fold already
  carries: strict UTF-8 decode, White_Space, punctuation, and Rust-semantics lowercase.
- `tests/integration.tcyr` (the 53 Rust integration tests), `tests/records.tcyr`, and the Rust unit
  tests the suites had not carried. A bench for prefix search on a prebuilt trie, the Rust's workload.

### Verified

- **Tests:** 28 suites, 1,426 assertions, 0 failures. `cyrius audit` is clean: fmt, lint, docs,
  tests, bench.
- **Fuzz:** `cyrius fuzz` passes with every round-trip property enforced; the 3.1.2 harness had
  tolerated the ARPABET and untrimmed-key cases. The run found an off-by-one in the new UTF-8
  decoder, and a parse table the harness's `alloc_reset()` freed. Both are fixed; the table now lives
  in its own mapping.
- **dist:** `dist/shabdakosh.cyr` was rebuilt and linked by a consumer.
- **Rust comparison:** the English dictionary dump, every export and every API scenario were diffed
  against the built Rust crate. All matched except the changes listed above.
- **Benchmarks**, A/B against the 3.1.2 tree on the same machine:
  - static lookups are faster (hit ~113 ns against 125; a single pass finds length and case);
  - construction and dictionary lookups are unchanged within noise;
  - the format layer's new checks cost `to_ipa` +12%, `to_cmudict` +8–10%, binary serialize +1–8%
    and deserialize +6–14% ([benchmarks](docs/benchmarks.md)).

## [3.1.2] — 2026-11-17

Dependency refresh, the perfect-hash static dictionary, and a fuzz harness. `svara` 3.6.3 ->
**3.14.0**, `varna` 2.5.2 -> **2.6.0**, and transitively `hisab` 3.4.1 -> **3.5.0**, `naad` 2.3.3 ->
**2.3.5**, `goonj` 2.3.1 -> **2.3.2**. Each is its dep's newest tag, and all pin cyrius **6.7.18**,
which stays the pin (it is still the newest release). sakshi stays 2.5.10, now as the stdlib leaf:
svara 3.6.4 dropped its package, so `cyrius.lock` commit-pins 5 deps, not 6. `lib/` and
`cyrius.lock` were regenerated from scratch; `cyrius deps --verify` and `--locked` pass.

No API removed, no signature changed. **997 assertions / 26 suites** (934 in 3.1.1).

### Added

- **`static_dict` is a compile-time perfect hash.** The Rust baked the dictionary into a
  `phf::Map` with `build.rs` + `phf_codegen`; the port had a lazily built singleton instead,
  because CYRIUS had no const-eval. cyrius answered that gate at 6.7.2 with `const fn` and the
  generated-`.cyr` idiom, and this uses the idiom:
  - `programs/gen_cmudict.cyr` also writes **`src/dictionary/_static_phf_data.cyr`** (56 KB): a CHD
    "hash and displace" table, the scheme `phf` uses, over the 10,617 keys. Its slots point into
    the existing `_cmudict_data.cyr` pieces, so no entry data is written twice. Seed 0 succeeds
    in 0.07 s, the generator checks every key before writing, and both files regenerate byte for
    byte.
  - **`src/dictionary/phf.cyr`** holds the hash (FNV-1a with an A-Z fold, then fmix64), the bucket
    and slot math and the base-32 codec. The generator and the runtime both include it.
  - A lookup is one hash, one displacement, and one key compare against the packed bytes. Nothing
    is built up front. A hit decodes its one entry and caches it by slot, so the same word returns
    the same entry pointer afterwards, as Rust's `&'static StaticEntry` does.
  - Measured against 3.1.1 on the same machine:

    | | 3.1.1 | 3.1.2 |
    |---|---:|---:|
    | first static lookup in a process | 8.4–9.0 ms | 31–36 µs |
    | static lookup hit | 152 ns | 124 ns |
    | static lookup miss | 184–262 ns | 125–139 ns |
    | static lookup with capitals | 184 ns | 124 ns |

    A miss, a repeated hit and a capitalised word allocate nothing; the dictionary lookup copies a
    capitalised word to lowercase. The first hit allocates the 85 KB slot cache.
  - Both modules are in `[lib].modules`, ahead of `static_dict.cyr`, so the bundle carries them.
- **`fuzz/parsers.fcyr`**, a fuzz harness over every untrusted-input path: CMUdict, IPA text,
  JSON, binary, PLS and SSML parsing, IPA words, the three notations, the report JSON codecs, the
  static lookup and script detection. Each case is a seed (real exports, hand-written annotations,
  words in six scripts) after 1–4 seeded mutations. It is placed flush against a PROT_NONE page,
  so a read past the input faults. An accepted input must survive export -> parse -> export.
  Deterministic, about 10 s for 3,000 cases a parser target. It passes plain, under `--poison`
  (same digest) and `--bounds`, and a 10x soak (670,000 cases) passes. `<binary> <target> <case>`
  replays one case. It replaces the scaffold stub `tests/shabdakosh.fcyr`, and CI now runs
  `cyrius fuzz`.
- **Tests** (+63): the static dictionary's whole key set against `shbdk_dict_english()`, entry
  for entry, plus no-load, no-allocation, same-pointer, near-miss and key-compare groups. The
  compare tests search for queries that land in the very slot of the key they imitate. Seven
  mutants of the new code each fail a test: no `'|'` stop, no end check, no case fold in the
  compare, no fold in the hash, no compare at all, no cache, and a wrong locator width. Also regression checks for the fix below, and pins on
  the varna 2.6.0 outputs listed under *Changed*.

### Fixed

- **A CMUdict file with a non-finite `@freq` could not be loaded back.** `@freq=1e999` parsed to
  infinity, and `to_cmudict` wrote `@freq=inf`, which the parser refused: the 2026-07-05 junk
  check allowed only digits, `.`, `+`, `-` and `e`. Found by the new fuzz harness. The parser now
  takes what Rust's `f32::from_str` takes: an optional sign, then `inf`, `infinity` or `nan` in any
  case, as the whole token. Junk such as `infx` or `nan0` is still refused, and NaN is written as
  `NaN`, as Rust's `Display` writes it. The six new checks that read a non-finite value or load
  one back fail on 3.1.1.
- **`docs/examples/roundtrip.cyr` built with three warnings** (a `Str` passed where a `cstring`
  is expected). It uses `str_cstr` now.

### Changed

- **varna 2.6.0 changes four outputs.** None comes from shabdakosh code, and each is now pinned by
  a test:
  - `dict.validate()` on the Spanish Swadesh dictionary reports 3 invalid entries, not 10. The
    inventory gained the tap ɾ and dropped the allophones β ð ɣ, so `todo` (ð) is now invalid.
  - The Portuguese inventory is European Portuguese, so `w` and `j` are no longer phonemes.
  - Hindi `नहीं` parses to [n ə i], not [n ə]. varna now spells ĩ as i + U+0303, and the IPA
    parser keeps the i and skips the mark, as Rust's `parse_ipa_word` does.
  - Glagolitic and Bopomofo words are detected (`Glag`, `Bopo`), and `script_all_codes` has 21
    scripts, not 19.

  English validation is unchanged (5,468 of 10,617), and every export of the English dictionary
  is byte-identical to 3.1.1.
- **The static dictionary's entries are its own.** Through 3.1.1,
  `shbdk_static_lookup_entry(w)` returned the same pointer as a lookup in `shbdk_static_dict()`.
  Now they are separate objects with equal content. `shbdk_static_dict()` itself is unchanged.
- **`build/shabdakosh` grew from 4.70 MB to 5.33 MB** (1.21 -> 1.35 MB with `CYRIUS_DCE=1`).
  Most of it is varna 2.6.0 (+252 KB of source: transliteration tables, sources, allophone sets)
  and svara 3.14.0 (+67 KB); the perfect-hash table is 56 KB. `dist/shabdakosh.cyr` grew from
  483 KB to 549 KB.
- **`_shbdk_cmudict_decode_entry`** is split out of the loader so the static dictionary decodes
  one entry with the same code. Construction time is the same (alternating runs, ~7.8 ms both).
- **The backlog moved into the roadmap.** `docs/development/backlog.md` is gone. Its open items
  are in `roadmap.md` under *M3 — Retire `rust-old/`*, *Open decisions* (five, two of them found
  by the fuzz harness and the same in the Rust), *Gated* and *By design*. The completed items it
  still listed were dropped; their record is this file.

### Verified

- **Output**: a differential program (all 101 phoneme ordinals, every English export, validation
  and phonotactics for six dictionaries, the four lexicon dictionaries, script detection) differs
  from 3.1.1 only in the varna outputs above.
- **Deps**: the 23 varna functions shabdakosh calls keep their 2.5.2 signatures, and the 101
  `SVARA_PH_*` ordinals are unchanged. svara 3.9.0–3.14.0 changed synthesis output only.
- **Consumer build**: a local-mode consumer folds the 3.1.2 bundle with svara 3.14.0 and varna
  2.6.0. It runs static lookups before any dictionary exists, then a lookup, Glagolitic
  detection, JSON and binary round trips, a lazy mmap reopen and the `portuguese` lookup.
- **Audit and warnings**: `cyrius audit` exits 0 (its scope now includes `fuzz/`), and the build,
  suites, examples and harness emit no compiler warnings.
- **Benchmarks**: every row that existed in 3.1.1 is within its noise. Construction read 8.2–8.4
  ms in today's full runs, against 7.8 ms recorded for 3.1.1; alternating runs of the 3.1.1 and
  3.1.2 loaders give ~7.8 ms for both. `docs/benchmarks.md` has the new rows.

## [3.1.1] — 2026-11-07

Toolchain and dependency release. `cyrius` 6.7.9 -> **6.7.18**, `svara` 3.6.0 -> **3.6.3**, `varna`
2.5.0 -> **2.5.2**, and transitively `hisab` 3.4.0 -> **3.4.1**, `naad` 2.3.0 -> **2.3.3**, `goonj`
2.1.0 -> **2.3.1**, `sakshi` 2.5.8 -> **2.5.10**. Each is its dep's newest tag, and all pin cyrius
6.7.18. `lib/` and `cyrius.lock` were regenerated from scratch, and `cyrius deps --verify` and
`cyrius deps --locked` both pass.

No source, API or output change. **934 assertions / 26 suites**, the same as 3.1.0. svara 3.6.3
keeps its consumer floor at cyrius 6.7.2.

### Changed

- **`lib/`**:
  - Added `simd.cyr`, which goonj 2.3.1 includes for its AVX2 check.
  - Added `lib/unicode/`, seven files of case-folding, category and normalization tables that
    the 6.7.18 `bayan` monolith now includes.
  - 32 other vendored files moved to their 6.7.18 or tag copies.
- **`build/shabdakosh` grew from 3.54 MB to 4.70 MB.** Most of it is the `bayan` monolith,
  which grew from 736 KB to 995 KB of source and pulls in 353 KB of those tables. The default
  build keeps unreachable functions; with `CYRIUS_DCE=1` the binary is 1.21 MB.

### Verified

- **Output**: the differential program from 3.1.0 produces 6.4 MB that are byte-identical to
  3.1.0 on 6.7.9. That holds with the hash seed pinned, and in three runs with random seeds.
- **Deps**:
  - All 101 `SVARA_PH_*` ordinals are unchanged.
  - All 16 varna functions shabdakosh calls still exist.
  - `cyrius deps` still says it kept the stdlib `sakshi` over the dep's copy, as on 6.7.9. The
    two files are byte-identical (2.5.10).
- **Generated files**: `_cmudict_data.cyr` regenerates byte for byte, and the smoke binary
  prints what it did on 6.7.9.
- **CI replay**: a clean copy with no sibling checkouts passes `cyrius deps --locked` and all 26
  suites.
- **Consumer build**: a local-mode build folds the 3.1.1 bundle with svara 3.6.3 and varna
  2.5.2. It passes a lookup, a JSON round trip, a binary save, a lazy mmap reopen and the
  `Portuguese` lookup.
- **Audit and warnings**: `cyrius audit` exits 0, with fmt, lint and docs clean, and the build
  and suites emit no compiler warnings.
- **Benchmarks**: in five alternating runs of each build, every bench row is within a few
  percent of 3.1.0. `docs/benchmarks.md` has the 6.7.18 numbers.

## [3.1.0] — 2026-11-07

Toolchain and dependency release, moving to the cyrius 6.7 language minor. `cyrius` 6.6.20 ->
**6.7.9**, `svara` 3.5.6 -> **3.6.0**, `varna` 2.4.3 -> **2.5.0**, and transitively `hisab` 3.3.7 ->
**3.4.0**, `naad` 2.2.5 -> **2.3.0**, `goonj` 2.0.6 -> **2.1.0**, `sakshi` 2.5.7 -> **2.5.8**. svara
3.6.0 and varna 2.5.0 are the tags pinned to exactly 6.7.9. `lib/` and `cyrius.lock` were
regenerated from scratch, and every vendored file is byte-identical to its tag or to the 6.7.9
stdlib snapshot.

It is a minor because the floor for consumers moves: svara 3.6.0 needs cyrius 6.7.2 or later. It
also closes three parity gaps with `rust-old/`, which change output (see *Fixed*).

No API change. **934 assertions / 26 suites**: the 873 from 3.0.8, 14 regression checks for the
fixes below, and 47 for the new string sort. `cyrius audit` stays clean. All 101 `SVARA_PH_*` ordinals are unchanged.

### Fixed

All three predate 3.1.0. Each regression check was confirmed to fail before its fix.

- **`portuguese` could not be found in the built-in dictionary.** Rust's `build.rs` lowercases every
  word; `programs/gen_cmudict.cyr` did not, so the one mixed-case entry in `data/cmudict-5k.txt`
  was stored as `Portuguese`, which a lowercasing lookup never reaches. The generator now
  lowercases, and the regenerated `_cmudict_data.cyr` differs by that one character.
- **`to_binary` wrote words in hash order.** Rust writes through `BTreeMap`s, so its keys are
  sorted. Since the stdlib hashmap gained a per-process seed (cyrius 6.5.39), the same dictionary
  gave different bytes on every run. Both maps are now written in byte order. The reader accepts
  any order, so files from earlier versions still load.
- **`to_json` wrote `user_entries` in hash order**, where Rust's `BTreeMap` sorts them. `entries` is
  sorted too now: Rust leaves its order unspecified, and sorting it makes the whole export
  byte-reproducible.

Checked against 3.0.8 with the same differential program as the toolchain move: the JSON, PLS and
binary exports decode to the same content apart from that one key, 10 of its 17 sections are
byte-identical, and the JSON and binary round trips now come back with 0 differences (2 before).
Run three times with random hash seeds, its output is byte-identical every time.

**Cost:** sorting is not free. Through the old shared sort, 10,617 keys took about 10 ms and
`binary serialize` rose from about 4 to 14 ms. The faster sort below brings it to about 6.4 ms,
and `to_json` back to about where it was unsorted. `binary deserialize` measured about 15 % faster,
for a reason not established.

### Added

- **`to_json` bench** in `benches/hotpath.bcyr`, since that path now sorts.

### Changed

- **`_shbdk_sort_strs` has its own merge sort, about 4x faster.** It sorted through the generic
  `_shbdk_msort`, paying a `fncall2` per comparison, a `vec_get` / `vec_set` per access and a
  copy-back per pass: about 9.5 ms for the 10,617 English keys. It now keys each string by its
  first 8 bytes as one integer (sign bit flipped, so a signed compare orders bytes as unsigned),
  falls back to a full compare only when those tie, and swaps two raw buffers per pass: about
  2.4 ms. Measured against the previous build: `binary serialize` -52 %, `to_ipa` -39 %,
  `to_cmudict` -37 %, `to_json` -16 %, others within noise. The order is unchanged: the 6.3 MB
  differential output is byte-identical, and a new test requires the generic sort's exact object
  order on edge cases (bytes >= 0x80, embedded NULs, prefixes, ties past byte 8) and on the
  English keys. It fails if either the sign flip or the tie-break is removed. `_shbdk_msort`
  still serves the comparator sorts in `validate.cyr`.
- **`dyn` renamed in `tests/static_dict.tcyr`.** cyrius 6.7.8 made it a reserved word. This was the
  only source that 6.7.x stopped compiling.
- **`tests/trie.tcyr` compares with `str_eq_cstr`.** It passed a `Str`'s data pointer to `streq`,
  which relies on a NUL terminator a `Str` does not promise. The compiler warns about this.
- **`cyrius tests tests` -> `cyrius test tests`** in `CLAUDE.md`, `README.md`, `CONTRIBUTING.md` and
  the guides. 6.7.6 deprecated the old spelling.
- **Dropped the `[deps.svara]` warning about `path =`.** Since cyrius 6.7.6 a `path` beside `git` and
  `tag` is a dev override, used only with `CYRIUS_LOCAL=1` or `--local`, so a default build always
  builds the tag.

### Verified

6.7.x changes what some code means, not just what compiles, so two checks went beyond the suite:

- **Source sweep**, with comments and strings stripped, over `src/`, `tests/`, `benches/` and
  `programs/`: no lone `!` (dropped by the lexer before 6.7.3), no unary `-` or `~` on a constant
  (rebound in 6.7.9), no typed `*T` or derefs (narrowed in 6.7.8), no `for` loops, no `bool`.
- **Differential run**: one program drives the public surface (all 101 phonemes through every
  notation, every word through lookup, syllabification and all three notations, every export and
  round trip, validation, detection, the varna languages, overlay, morphology, heteronyms, G2P,
  lazy mmap). With the hash seed pinned, its 6.3 MB of output was byte-identical to 3.0.8 before
  the fixes above, so the toolchain move by itself changed no output.

## [3.0.8] — 2026-11-07

Toolchain and dependency release. `cyrius` 6.6.3 -> **6.6.20**, `svara` -> **3.5.6**, `varna`
2.4.1 -> **2.4.3**, and transitively `hisab` 2.22.1 -> **3.3.7**, `naad` 2.2.2 -> **2.2.5**,
`goonj` 2.0.4 -> **2.0.6**, `sakshi` 2.5.1 -> **2.5.7**. This is the set matched to 6.6.20:
svara 3.5.6 and varna 2.4.3 are the last tags on it, and the stdlib folds (`sakshi`, `bayan`,
`ganita`, ...) are the copies the toolchain bundles. `lib/` and `cyrius.lock` were regenerated
from scratch, and every vendored dep is byte-identical to its tag's `dist/` bundle.

No API change. **873 assertions / 26 suites**, same as 3.0.7 on 6.6.3. All 101 `SVARA_PH_*`
ordinals are unchanged, and regenerating `_cmudict_data.cyr` reproduces it byte for byte.

### Fixed

- **The svara tag pin was inert.** `[deps.svara]` set `path = "../svara"` beside `git` and `tag`,
  and an existing `path` makes both of those inert: `cyrius deps` copies from the sibling with no
  clone and no commit pin. So the vendored svara was 3.5.5 while the manifest said 3.5.4, the lock
  had no svara row, and any `cyrius build` or `cyrius test` could re-vendor whatever `../svara` had
  checked out. With the sibling at 3.6.1, that also pulled the 6.7.x `hisab`, `naad` and `goonj`
  and broke all 26 suites. `path` is gone, so svara now resolves from its tag and is commit-pinned.

### Changed

- **`json_v_obj_get` -> `bayan_json_v_obj_get_by_cstr`, 11 call sites** in `format/json.cyr` and
  `validate.cyr`. bayan deprecated the bare name and forwards it to `_by_cstr`, and every key here
  is a C string, so behaviour is unchanged. Consumers no longer see the deprecation warnings.
- **`dist/shabdakosh.deps`: 21 leaves -> 1 (`mmap`).** Since cyrius 6.6.18 a sidecar lists only
  what the compile-verify proves the bundle needs beyond its named deps. Nothing is lost: a
  from-scratch consumer declaring only 7 stdlib leaves still gets `bayan`, `hashmap`, `sakshi`,
  `math` and `ganita` through svara and varna, and passes a lookup, JSON round trip, binary save
  and lazy mmap reopen.
- **`lib/`**: `callback.cyr` and `hashmap_fast.cyr` dropped (stale, nothing includes them);
  `alloc_cx.cyr`, `chrono.cyr` and `poison.cyr` added (leaves the 6.6.x stdlib now includes). The
  lock gains the svara commit pin and a toolchain row.
- **`cyrius audit` now exits 0.** It failed on 6.6.3 too; 6.6.20 only added to the docs leg, because
  cyrdoc stopped counting `#must_use` as documentation. 62 fns gained a doc comment, 27 lines over
  120 columns were wrapped, `cyrius fmt` was applied to the files it flagged, and two comments
  that lint read as untracked deferrals were reworded. The cleanup changed no library code: with
  comment lines stripped, all 26 `[lib]` modules match 3.0.7 apart from the rename above. The two
  PLS test fixtures are split across literals by a new `_join` helper and keep the same bytes.

## [3.0.7] - Unblocked by cyrius 6.6.3

Toolchain-pin release. `cyrius` 6.6.2 -> **6.6.3**; no source change.

6.6.2 could not compile this project. `#inline` became a real directive at cyrius
v6.5.63, which taught the compiler's PASS 2 to arm the directive — but PASS 1, the
declaration-collection scan, was never taught to CONSUME the token. An unconsumed
directive there falls through to the catchall and **terminates the scan**, so every
declaration after the first `#inline` went unregistered and the next `#derive`d
struct reached the parser as an unknown top-level token. The error named the struct,
which was innocent, hundreds of lines from the real trigger.

cyrius 6.6.3 closes both halves in all seven per-target compiler forks. Re-vendored
and rebuilt against it; tests green.

## [3.0.6] — 2026-09-01

Toolchain pin to cyrius **6.5.37** and a sidecar correction that unblocks consumers.

### Fixed — `dist/shabdakosh.deps` named three VENDORED deps as stdlib leaves

The sidecar listed `hisab`, `goonj` and `naad` among its stdlib requirements. None of them is
a cyrius stdlib module — they are vendored dependencies pulled in through `src/main.cyr`, the
umbrella that `cyrius distlib` scans for `include "lib/X.cyr"` lines. The scan correctly
captured "these must be in scope" but tagged them as *stdlib*, and a consumer's `cyrius deps`
then hunted for them in the stdlib and failed outright:

```
error: dep shabdakosh requires 'hisab' but it is not in the cyrius stdlib
```

⭐ **Over-reporting is the fatal direction.** An under-reported sidecar fails silently at the
consumer's compile step; an over-reported one is a HARD resolver error before compilation is
reached — the same shape that left `crab` and `puka` unable to resolve `dhancha` at all.

Fixed upstream in cyrius 6.5.37, which validates every captured leaf against the stdlib
snapshot at generation time, so the names are dropped by construction. Regenerating here picks
that up: **24 leaves → 21**, and all 21 now resolve.

⚠ No source change was needed or made. `src/main.cyr`'s includes are correct — they carry the
dependency chain the bundled modules require, and removing them fails the build with 42
undefined functions. Only the published metadata was wrong.

### Changed

- `cyrius` pin **6.5.36 → 6.5.37**.
- `lib/` re-synced from the 6.5.37 snapshot (34 files).
- `dist/shabdakosh.cyr` + `dist/shabdakosh.deps` regenerated.

### Known issue — `lib/sakshi.cyr` stays at 2.4.11

The pinned 6.5.37 snapshot ships sakshi **2.4.12** (which fixes a negative-depth buffer
underflow in `sakshi_span_enter`), and `cyrius lib sync` writes it correctly — but the next
`cyrius deps` reverts it to **2.4.11**, byte-identical to `../svara/lib/sakshi.cyr`. The
resolver is pulling a declared *stdlib* leaf from a named dep's own `lib/` instead of the
pinned snapshot, so the two commands fight and `deps` wins.

This is a cyrius resolver defect, not a shabdakosh one, and is filed upstream. It does not
affect this release: the build is clean and all 83 tests pass.


## [3.0.5] — 2026-09-01

Backlog sweep. Every actionable item on `docs/development/backlog.md` is now
closed — two parity gaps against `rust-old/`, three test-coverage gaps, three
tech-debt items and the empty examples directory — plus one further parity gap
found while closing them. The only entries left open are the two gated on
upstream Cyrius const-eval (`static_dict` perfect hash, then retiring the
oracle), one AGNOS-only branch that Linux cannot reach, and one newly-raised
cross-crate decision that needs an ADR. 26 suites / 873 assertions green
(was 821).

### Fixed

- **`@freq` is emitted in Rust's `Display` shape.** `to_cmudict` wrote six fixed
  decimals (`@freq=0.500000`); Rust writes `{freq}`, the shortest text that
  round-trips (`0.5`, `0.85`, `1`, `0`). Trailing zeros and a bare trailing `.`
  are now trimmed. *(bayan's Grisu2 writer was the obvious alternative and is
  worse here: it is shortest-or-**near**-shortest, and the stdlib's `f64_parse`
  lands 1 ULP off on values like `0.85`, so the pair emits
  `0.8500000000000001`. Fixed-6 rounding absorbs that.)*
- **`@freq` / `@region` are recognized only at whitespace-token starts.** Rust
  does `comment.split_whitespace()` then `token.strip_prefix("@freq=")`; the port
  scanned for `@` anywhere on the comment line, so it accepted
  `;;; note@freq=0.5`, which Rust ignores. The comment is now tokenized first.
- **VT and FF count as whitespace in the CMUdict parser.** `_shbdk_fmt_is_ws`
  covered space/tab/CR but not VT (11) or FF (12), which Rust's
  `trim()` / `split_whitespace()` do treat as whitespace — so `CAT\x0bK AE T`
  tokenized differently from the oracle. Same defect class as the `notation.cyr`
  tokenizer fixed at 3.0.0; this second copy was overlooked then. *(Found while
  closing the item above, not previously on the backlog.)*

### Changed

- **One shared NUL-terminated copy primitive.** `shbdk_copyz` (`src/error.cyr`)
  replaces five near-identical helpers — `_shbdk_fmt_dup`,
  `_shbdk_fmt_lower_dup`, `_shbdk_bin_dup`, `_shbdk_trie_dup_n`, `_shbdk_dupz`
  and `_shbdk_substr_cstr` — which differed only in how they addressed the
  source, and which disagreed about the allocation-failure sentinel (`0` vs
  `""`, where a `0` would have been dereferenced by several callers). They are
  now one-line wrappers over a primitive that clamps a negative length and
  uniformly returns `""`.
- **One shared cstring comparator.** `shbdk_cstrcmp` (`src/error.cyr`) replaces
  the byte-identical `_shbdk_cstr_cmp` (detect.cyr) and `_shbdk_wordcmp`
  (validate.cyr). The backlog had kept them apart because sharing would couple
  two sibling modules; that no longer applies now L0 hosts the shared primitives
  — both modules depend on L0, not on each other.
- **`SHBD` magic bytes are named** — `SHBDK_BIN_MAGIC_S/H/B/D` instead of bare
  `83/72/66/68` literals at both the write and the read site.

### Added

- **`docs/examples/` is no longer empty** (it held only a `.gitkeep` while
  CLAUDE.md advertised runnable examples). Two programs that build and run from
  the repository root, plus a README with the build lines and the five things
  they exist to demonstrate:
  - `quickstart.cyr` — open the built-in dictionary, look a word up, render it
    as IPA / ARPABET / X-SAMPA.
  - `roundtrip.cyr` — build a dictionary, look up, apply and remove a user
    override, round-trip through CMUdict text, IPA text, JSON, PLS, SSML and the
    binary format (in memory and on disk), then prefix-search and coverage over
    the built-in dictionary.
- **Test coverage for the three gaps the backlog listed** (+52 assertions):
  `from_simple_entries` (including the parity detail that it stores keys
  verbatim where `insert` lowercases); the `#[non_exhaustive]` fallthrough arms
  for an unknown notation tag; and every reachable `lazy_open` failure path plus
  the invariant its untestable branch must preserve — `lazy_open` and
  `load_binary_file` decode the same file to the same dictionary.
- **[Architecture note 001](docs/architecture/001-phoneme-ipa-bridge-and-validation.md)**
  — the phoneme↔IPA bridge, and why `shbdk_dict_validate(shbdk_dict_english())`
  reports 5,468 of 10,617 entries as invalid. Measured and attributed: varna
  spells affricates with the tie bar (`t͡ʃ`) while this crate emits the bare
  `tʃ` (1,070 entries); ARPABET `IY` maps to `SVARA_PH_VOWEL_E` → IPA `e` rather
  than `iː` (2,306); and varna's `en` inventory has no NURSE vowel and only two
  of the five English diphthongs (3,358). **Not a port defect** — `rust-old/`
  behaves identically — so closing the one part that is ours would be a
  deliberate divergence from the oracle and needs an ADR first. Tracked on the
  backlog; no behaviour changed in this release.

## [3.0.4] — 2026-09-01

Priority-1 audit sweep: correctness, security hardening, performance, and the two
parity/portability gaps the audit turned up. No API removals; two new public
functions and one new public constant. 26 suites / 821 assertions green (was 689) — 132 of them new
regressions for the defects below.

### Fixed

- **Corrupt text export from any cmudict-backed dictionary (HIGH).** Base-dictionary
  map keys are `Str` VIEWS into the packed `_cmudict_data` pieces: `str_len` is
  right, but the bytes are **not NUL-terminated**. `shbdk_to_cmudict`,
  `shbdk_to_cmudict_with_user`, `shbdk_to_ipa` and both `validate` report builders
  read those keys with `str_data()` and handed them to cstr APIs, which ran to the
  next NUL — the rest of the ~22 KB piece. `shbdk_to_cmudict(shbdk_dict_english())`
  emitted **128,695,456 bytes instead of 299,744**, every word followed by the
  packed tail of its shard. Six call sites now use `str_cstr()`. The tests missed
  it because they only ever exported dictionaries built by `parse_cmudict`, whose
  keys *are* NUL-terminated.
- **Stack overflow in `prefix_search` on a long word (HIGH, DoS).**
  `_shbdk_trie_collect` recursed once per path byte, so its stack depth was the
  word length — attacker-controlled (`from_binary` accepts u16-length words;
  `parse_cmudict` has no limit at all). A ~63 KB word already exhausted the 8 MB
  stack: a corrupt `.bin` plus one `prefix_search` was a reliable SIGSEGV. The walk
  is now iterative over preallocated frame arrays; a 2 MB word is fine.
- **`shbdk_lazy_open` had no file-size ceiling (MEDIUM, DoS).** The non-mmap loaders
  always capped at 8 MB and failed loud; the mmap path did not, so a huge or sparse
  file was mapped whole and fed to a decode loop whose length is proportional to
  the blob. Now capped identically.
- **`lazy.cyr` used a raw `syscall(8, …)` for `lseek` (MEDIUM, portability).** #8 is
  `lseek` only on x86-64 Linux/macOS — on aarch64 Linux it is a different call, and
  on AGNOS `lseek` is #58, so the mmap path misbehaved off x86-64. It now uses
  io.cyr's `xlseek`, whose `SYS_LSEEK` is resolved per target.
- **`merge` / `merge_conservative` aliased entries (MEDIUM, parity).** Both inserted
  the source's `ShbdkDictEntry` pointer where Rust inserts `entry.clone()`, so
  after `a.merge(b)` an `add_pronunciation` through either dictionary mutated both.
  Entries are now deep-cloned. (Was the top open item in `docs/development/backlog.md`.)

### Changed

- **Dictionary-scale sorts are O(n log n) (performance).** `_shbdk_sort_strs`
  (mod.cyr) and `_shbdk_sort_by_word` (validate.cyr) were insertion sorts running
  over every dictionary key — ~56M byte-wise compares for the 10,617-entry built-in
  dict. Both now share one stable bottom-up merge sort, `_shbdk_msort`, in the
  keystone. Ordering and stability are unchanged. `detect.cyr`'s sort stays an
  insertion sort on purpose: it is self-contained by design (its test links it
  without the keystone) and sorts a handful of language codes.
- **File loaders size their buffer to the file.** `shbdk_load_cmudict_file` and
  `shbdk_load_binary_file` each allocated a flat 8 MB read buffer per call out of a
  bump allocator that never frees — a few hundred reloads exhausted memory
  regardless of file size. The 8 MB ceiling is unchanged (and now the named
  `SHBDK_MAX_FILE_BYTES`), but it is checked up front against the real size.
- **`prefix_search` sizes its path buffer to the trie.** It allocated a flat
  `prefix + 65536` bytes per call — 64 KB of permanent arena for every
  autocomplete keystroke — while *still* silently dropping any longer word. The
  trie now tracks its longest word (`PrefixTrie` grew to 24 bytes) and the buffer
  is exact: nothing is dropped, and a normal dictionary needs ~30 bytes.
- **`detect_script` decodes the word once.** It re-walked the word's UTF-8 for each
  of varna's 19 scripts and heap-allocated an out-cell per walk; it now decodes
  once into a vec and the out-cell is a stack slot.

### Added

- **`shbdk_dict_entry_clone` / `shbdk_pronunciation_clone`** — deep copies (Rust's
  derived `Clone`), used by the merge fix and useful to consumers directly.
- **Hardening across the allocation and callback paths** (the zero-panic contract):
  every input-proportional `alloc()` is checked for the 0 that `alloc` returns on
  failure rather than writing through it; the byte-range copy helpers clamp an
  inverted range; `shbdk_to_binary` fails as an empty `Str` and
  `shbdk_save_binary_file` refuses to write it; a 0 heteronym resolver or 0 G2P
  `predict_fp` no longer becomes an indirect call to address 0; and
  `shbdk_dict_lookup_entry(d, 0)` returns "not found" instead of dereferencing null.
- **`to_cmudict` / `to_ipa` benchmarks.** The sorted-export path was unbenched,
  which is how both defects above survived three releases.

### Performance (10,617-entry built-in English dictionary)

| operation | 3.0.3 | 3.0.4 |
|---|---|---|
| `to_cmudict` | 1,780 ms / 539 MB arena / 128 MB output | 18 ms / 2 MB / 300 KB output |
| `to_ipa` | 1,892 ms / 540 MB arena | 18 ms / 2.6 MB |
| `to_pls` | 873 ms | 25 ms |
| `dict.validate()` | 317 ms / 67 MB arena | 56 ms / 3.4 MB |
| `prefix_search` ×100 | 16.1 ms / 7.0 MB arena | 6.3 ms / 0.8 MB |
| whole probe run, total arena | 1,194 MB | 48 MB |

Lookup is unchanged at ~128 ns (hit) / ~153 ns (miss).

## [3.0.3] — 2026-08-31

Toolchain + dependency refresh to the current AGNOS chain. One mechanical source
change (a renamed bayan entry point); no API or behavior change — the
689-assertion suite (26 files) passes unchanged, benchmarks are flat, and the
checked-in CMUdict codegen regenerates byte-identically.

- **Changed**: toolchain pin 6.4.12 → **6.5.36** (current release; clears the
  wrapper/manifest drift warning). `lib/` re-synced from the 6.5.36 snapshot.
- **Changed**: svara pin 3.1.0 → **3.5.4**, which carries its own dependency
  refresh (hisab 2.6.7 → 2.11.2, naad 2.1.1 → 2.2.1, goonj 2.0.0 → 2.0.4) and
  sakshi 2.4.2 → 2.4.11. shabdakosh consumes only svara's `SVARA_PH_*` phoneme
  identities, which are unchanged.
- **Changed**: varna pin 2.0.0 → **2.4.1** (adds `tone` + `features` modules
  upstream). The script-range / inventory / phonotactics / Swadesh surfaces
  `validate.cyr`, `detect.cyr`, and `lexicon.cyr` consume are unchanged.
- **Changed**: `[deps].stdlib` gains `slice` and `result` — varna 2.4.1's
  `dist/varna.deps` sidecar declares both as required leaves.
- **Fixed**: `shbdk_from_json`, `shbdk_validation_report_from_json`, and
  `shbdk_phonotactic_report_from_json` now call `json_v_parse_buf`. bayan renamed
  the cstr+len parse entry `json_v_parse_str` → `json_v_parse_buf` because
  Cyrius routes `X(str, …)` to `X_str`, which silently mis-dispatched the old
  name; without the rename the build fails on an undefined function.
- **Changed**: `dist/shabdakosh.cyr` regenerated at 3.0.3. Its
  `dist/shabdakosh.deps` sidecar now lists the full stdlib leaf set (24 entries)
  rather than just the three git-dep names — a distlib generator improvement in
  the newer toolchain.

## [3.0.2] — 2026-07-06

Dependency + toolchain pin hygiene. No API or behavior change — the 715-assertion
suite passes unchanged and the distlib is regenerated.

- **Changed**: svara pin 3.0.1 → **3.1.0** (its control-rate-glide synthesis
  release), and the dep block gains `path = "../svara"` (canonical path-for-local /
  git+tag-for-CI form). shabdakosh only consumes svara's `SVARA_PH_*` phoneme
  identities — unchanged in 3.1.0 — so this is a pin refresh for a consistently
  versioned chain, not a functional change.
- **Changed**: toolchain pin 6.4.10 → **6.4.12** (current release; removes drift,
  aligns with svara/shabda).

## [3.0.1] — 2026-07-06

Symbol-prefix correction ahead of the first downstream consumer (**shabda**, the G2P engine).
The whole public surface was renamed off the `shabda_` namespace so shabda — which links flat
against this distlib — can own it; the dictionary *shabda-kosh* now owns `shbdk_`. Purely
mechanical: the 689-assertion suite passes unchanged and the distlib is regenerated.

- **Breaking**: public prefix renamed `shabda_` → `shbdk_`, `SHABDA_` → `SHBDK_`, and `Sh<Name>` structs → `Shbdk<Name>` (269 exported symbols). API shape and semantics are unchanged. Done before any external consumer existed, so no real-world break — hence a patch, not a major.
- **Changed**: `dist/shabdakosh.cyr` regenerated with the new prefix; the `_cmudict_data.cyr` codegen symbols became `_shbdk_cmudict_piece` / `_SHBDK_CMUDICT_PIECE_*` (generator + checked-in data + consumer kept in lockstep).
- **Fixed**: `scripts/version-bump.sh` rewritten for the Cyrius toolchain — it edited a removed root `Cargo.toml` and ran `cargo generate-lockfile` (both Rust-era dead paths). It now writes `VERSION` (the `${file:VERSION}` source of truth) and regenerates the distlib bundle via `cyrius distlib` so `dist/shabdakosh.cyr` carries the version.

## [3.0.0] — 2026-07-05

Complete port of shabdakosh from Rust to the **CYRIUS** language (AGNOS toolchain). A
full-parity port: every Rust module reproduced against the preserved `rust-old/` oracle and
cross-checked by a 689-assertion suite across 26 test groups, plus a consumer-verified distlib
bundle (`dist/shabdakosh.cyr`).

- **Breaking**: Language change — shabdakosh is now a CYRIUS (`.cyr`) library, not a Rust crate. The API is flat, `shabda_`-prefixed C-style functions (`shabda_dict_lookup`, `shabda_parse_cmudict`, …) rather than Rust methods/traits/generics. Consumers pull `dist/shabdakosh.cyr`.
- **Breaking**: Errors are **sakshi** packed-i64 codes (`0 == ok`) instead of `thiserror` enums; fallible functions return a payload pointer (`0` == none) or a packed error (test with `shabda_is_err`).
- **Breaking**: Traits → function-pointer dispatch (G2P `FallbackDict`, heteronym resolver) and enum-tag dispatch (notation, lookup source); `Option<T>` → sentinels; `Result<T>` → pointer-or-0.
- **Feature**: full pronunciation surface — base dictionary (ARPABET/IPA↔svara phonemes), user overlay, O(1) hashmap lookup (~135 ns/hit), merge/diff, coverage, streaming lookup, prefix trie, heteronym context, G2P fallback chain.
- **Feature**: I/O formats — CMUdict / IPA / PLS / SSML text codecs (hand-written), JSON via the bayan DOM, and a compact hand-rolled binary format (replacing postcard); `LazyDict` (mmap-backed with a `file_read_all` fallback).
- **Feature**: varna-backed inventory + phonotactics **validation**, script/language **detection** (with a UTF-8 code-point decoder), and **Swadesh seed-dictionary constructors** (`shabda_from_lexicon`, `shabda_dict_spanish`/`hindi`/`german`/`sanskrit`).
- **Feature**: WASM binding surface (`WasmDict`) and the static dictionary (`static_dict`) ported as `.cyr` modules.
- **Feature**: base CMUdict data generated as a single checked-in `.cyr` module (`gen_cmudict.cyr`, the `build.rs` port); it fits under the distlib 1 MB per-module cap.
- **Changed**: `phf` static dict → lazy cached singleton — CYRIUS has no compile-time perfect hash; surface + lookup preserved, one-time ~9.6 ms load instead of a compile-time-baked table.
- **Removed**: C FFI (`ffi.rs`) — dead in the CYRIUS/AGNOS stack (no C-ABI consumers).
- **Removed**: the Rust `cli` binary and criterion harness — replaced by `.tcyr` tests and `benches/hotpath.bcyr` (see `docs/benchmarks.md`).

## [2.0.0] — 2026-04-01

Major release for shabda integration. Adds unified phoneme notation, syllabification,
morphological decomposition, and the complete v1.2–v1.4 feature set.

- **Breaking**: svara dependency bumped from 1.x to 2.0.0
- **Breaking**: `lookup_entry()` fast path skips `to_lowercase()` allocation when input is already lowercase — semantics unchanged, but internal storage relies on lowercase keys
- **Breaking**: `PrefixTrie` children switched from `BTreeMap` to `HashMap` — `search_prefix()` results are still sorted, but serialization order may differ
- **Breaking**: `#[non_exhaustive]` added to all public structs (`CoverageReport`, `HeteronymContext`, `InvalidEntry`, `ValidationReport`, `PhonotacticViolation`, `PhonotacticReport`, `StaticPronunciation`, `StaticEntry`, `Syllable`, `Morpheme`, `Decomposition`)
- **Feature**: `PhonemeNotation` trait — unified abstraction over ARPABET, IPA, and X-SAMPA (`notation` module)
- **Feature**: `Syllable`, `StressLevel`, `syllabify()` — syllable boundary detection using Maximal Onset Principle (`dictionary::syllable`)
- **Feature**: `Morpheme`, `MorphemeKind`, `Decomposition` — morphological decomposition tags for productive pronunciation (`dictionary::morphology`)
- **Feature**: `G2PModel` trait, `G2PResult`, `FallbackDict<M>` — neural/rule-based G2P fallback chain with confidence scores (`dictionary::g2p`)
- **Feature**: `FstModel` / `FstNotation` — Phonetisaurus WFST integration point
- **Feature**: Dictionary learning — `promote_prediction()`, `promote_if_confident()` on `FallbackDict`
- **Feature**: `PrefixTrie` — O(k) prefix search and autocomplete (`dictionary::trie`)
- **Feature**: Binary dictionary format via postcard — `to_binary()`, `from_binary()` (`binary` feature)
- **Feature**: PHF static dictionary — zero-allocation compile-time perfect hash lookups (`phf` feature, `dictionary::static_dict`)
- **Feature**: `LazyDict` — memory-mapped binary dictionary loading (`mmap` feature)
- **Feature**: `LookupStream` — zero-allocation streaming word-to-phoneme iterator
- **Feature**: Phonotactic validation — `validate_phonotactics()` detects forbidden sequences via varna constraints
- **Feature**: `CoverageReport` — text corpus coverage analysis
- **Feature**: `HeteronymResolver` trait — context-aware pronunciation selection for heteronyms
- **Feature**: C FFI — `extern "C"` API with opaque handles (`ffi` feature)
- **Feature**: WASM bindings — `WasmDict` via wasm-bindgen (`wasm` feature)
- **Feature**: `shabdakosh-cli` binary — import/export/merge/validate/diff/coverage/info (`cli` feature)
- **Performance**: Lookup 3x faster (skip allocation for lowercase inputs)
- **Performance**: Binary serialization 35% faster (zero-copy borrowing)
- **Performance**: Trie construction 18% faster (HashMap children)
- New feature flags: `binary`, `phf`, `mmap`, `ffi`, `wasm`, `cli`

## [1.1.0] — 2026-04-01

Multi-language foundation via varna integration.

- **Feature**: `varna` feature flag — optional dependency on varna for multi-language support
- **Feature**: Language-tagged dictionaries — `language()`, `set_language()`, `with_language()` for ISO 639 codes
- **Feature**: Inventory validation — `validate()` checks phonemes against varna's per-language inventories
- **Feature**: Lexicon ingestion — `from_lexicon()` converts `varna::lexicon::Lexicon` into a `PronunciationDict`
- **Feature**: Script detection — `detect_script()` identifies writing system from Unicode code points
- **Feature**: Language detection hint — `detect_language_hint()` suggests candidate languages by script
- **Feature**: Seed dictionaries — `spanish()`, `hindi()`, `german()`, `sanskrit()` constructors from varna's Swadesh lists
- **Feature**: New error variants — `PhonemeNotInInventory`, `UnknownLanguage`
- IPA length mark normalization in validation (handles convention differences)
- Serde backward compatibility: `language` field is optional, absent in v1.0 serialized data

## [1.0.0] — 2026-03-28

Initial stable release. 10K+ entry English dictionary with O(1) lookup, multiple notation
formats, and dictionary operations. Includes all pre-1.0 development (variant pronunciations,
metadata, IPA, PLS, SSML support).

- 10,600+ entry English pronunciation dictionary (CMUdict-derived, compile-time codegen)
- ARPABET-to-svara Phoneme bidirectional mapping (39 symbols)
- IPA module (`ipa.rs`) — bidirectional IPA-Phoneme mapping, `parse_ipa_word()`, `phonemes_to_ipa()`
- `PronunciationDict` with two-layer lookup: user overlay (BTreeMap) over base (hashbrown::HashMap)
- Variant pronunciations for 23 common heteronyms (read, live, wind, etc.)
- `Pronunciation` struct with `phonemes()`, `frequency()`, `region()` metadata
- `DictEntry` struct with multiple `Pronunciation` variants sorted by frequency
- `Region` enum (`GeneralAmerican`, `ReceivedPronunciation`)
- Import/export: CMUdict text, IPA text, W3C PLS XML, SSML `<phoneme>` tags, JSON (`json` feature)
- Dictionary merge (`merge()`, `merge_conservative()`) and diff (`diff()` → `DictDiff`)
- File I/O convenience wrappers (`std` feature)
- `no_std` + `alloc` support
- Serde Serialize + Deserialize on all types
- Criterion benchmarks for construction and lookup
