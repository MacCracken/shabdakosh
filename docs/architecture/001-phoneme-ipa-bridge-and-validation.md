# 001 — The phoneme↔IPA bridge, and what `dict.validate()` reports

**Status**: current as of 3.3.0 (2026-12-24), measured on varna 2.7.0. English `validate()`
flags **none of the 10,617** entries. It flagged 5,468 through 3.1.2 and 3,113 from 3.1.3 to
3.2.0, and those 3,113 were a gap in varna's English inventory, which varna 2.7.0 filled.

## The bridge

A pronunciation in this crate is a sequence of **svara** `SVARA_PH_*` ordinals. Validation turns
each ordinal into IPA and asks varna whether the language's inventory has it:

```
svara ordinal ──shbdk_phoneme_to_ipa (src/ipa.cyr)──→ IPA cstring
                                                        │
                                                        └──→ varna phoneme_has(inventory, ipa)
```

`shbdk_phoneme_to_ipa` writes one canonical symbol per ordinal, and covers all 100 svara phonemes
that have one (silence has none). Affricates carry their tie bar (`t͡ʃ`, `d͡ʒ`), as varna spells
them. `shbdk_ipa_to_phoneme` and `shbdk_parse_ipa_word` are lenient on the way in and accept the
common alternates: `ɝ`/`ɚ` for `ɜ`, `g` for `ɡ`, a bare `tʃ` / `dʒ`, the tie below `t͜ʃ`, the
ligatures `ʧ ʤ ʦ ʣ`, and `ɫ` for `l`.

Membership (`_shbdk_inventory_has_normalized`) treats two spellings as one phoneme:

- **length:** exact, then `+ː`, then without a final `ː` (svara's English vowels are unmarked, while
  varna's `en` lists `ɑː ɔː uː`);
- **the affricate tie, either way:** `t͡ʃ` and `tʃ`;
- **the NURSE vowel** (3.3.0): `ɜ`, which this crate writes, is there when the inventory has `ɝ`
  or `ɚ`. Those spell the same vowel with its r, and the IPA reader takes all three for one svara
  phoneme. varna's `en` lists `ɝ`.

## Why the count fell to 0

| Rejected IPA | 3.1.2 | 3.1.3 | 3.3.0 | What happened |
|---|---:|---:|---:|---|
| `tʃ`, `dʒ` | 1,070 | 0 | 0 | The port wrote bare affricates and varna lists tied ones. The writer now ties them, and membership accepts either. |
| `e` | 2,306 | 0 | 0 | ARPABET `IY` mapped to `SVARA_PH_VOWEL_E` (/e/). It is the FLEECE vowel, `SVARA_PH_VOWEL_LONG_I` (/iː/), which varna's `en` has. |
| `ɜ` | 2,051 | 2,051 | 0 | varna's `en` had no NURSE vowel. 2.7.0 has `ɝ`, and membership accepts it for `ɜ`. |
| `aɪ` | 970 | 970 | 0 | varna's `en` listed only two of the five English diphthongs (`eɪ`, `oʊ`). 2.7.0 has all five. |
| `aʊ` | 250 | 250 | 0 | (same) |
| `ɔɪ` | 87 | 87 | 0 | (same) |

The first two rows were the Rust's behaviour too: the Rust original (`3.1.3:rust-old/`) emitted bare
affricates and mapped `IY` to /e/. They are fixed for accuracy ([ADR 005](../adr/005-accuracy-over-rust-parity.md)), not
parity.

varna's English inventory is 40 phonemes since 2.7.0 (36 before: the last four are new):

```
p b t d k ɡ f v θ ð s z ʃ ʒ h m n ŋ ɹ l w j t͡ʃ d͡ʒ iː ɪ eɪ ɛ æ ɑː ɔː oʊ ʊ uː ʌ ə ɝ aɪ aʊ ɔɪ
```

The four were reported upstream (2026-11-17) rather than worked around: dropping them from the
check here would have hidden a real inventory question from every other varna consumer.

## Reading a report

Treat `shbdk_dict_validate` as "does this dictionary use only phonemes varna lists for the
language". The built-in English dictionary does, so a flag on an English dictionary names a word
to look at. Phonotactic validation (`shbdk_dict_validate_phonotactics`) agrees: the built-in
dictionary has 0 violations against varna's English profile.
