# Growing the word list

The built-in dictionary has 22,985 words. 10,617 came with the Rust original. 3.4.0 added 12,368, chosen by how
often they are used. This is how that was done, and how to do it again.

## What was done

`programs/pick_words.cyr` counts the words of public-domain texts and prints the most used ones that
`data/cmudict-5k.txt` lacks, with their pronunciation from the CMU dictionary. Its header says how it scores a word.
No list of word frequencies is used, because many forbid reuse.

- **11,999 words by use**, from 52 texts by 43 authors (3.8 million words). The program was asked for 12,000. One of
  them, an ethnic slur from the older novels, was taken out by hand. A new run prints it again.
- **369 words by hand**, in `data/word-choices.txt`: what those texts are too old or too bookish for. They are today's
  things ("smartphone", "restart"), units, ordinals, places, food, clothes and jobs.

The same file holds the other decisions: which words stay out, which of several pronunciations is meant ("lives" as in
"their lives"), and where the CMU dictionary has a slip ("tramps" with a z at the end).

**Checked:**

- A second program, written separately in Python, gave the same list, byte for byte.
- Every added word was compared with the word it comes from, and its spelling with its sound. The 463 irregular ones among
  the 2,000 most used were read one by one.
- 31 other texts, which had no part in the choice, measured the result:

| | before | after | all 126,052 CMU words |
|---|---:|---:|---:|
| running words that the dictionary has | 78.5 % | 96.0 % | 98.4 % |
| running words that shabda 3.3.0 says with a wrong sound | 7.9 % | 1.3 % | |

The second row counts only words that the CMU dictionary has, does not look at stress, and takes the weak vowels `AH0` and
`IH0` as equal. 4,706 different words came right and none went wrong.

## How to do it again

```sh
cyrius build programs/pick_words.cyr build/pick_words
curl -sSfLo build/cmudict.dict https://raw.githubusercontent.com/cmusphinx/cmudict/master/cmudict.dict
./build/pick_words pick build/cmudict.dict 2000 build/texts/*.txt > build/new.txt
```

1. Fetch the texts from a Project Gutenberg mirror (`https://gutenberg.pglaf.org/cache/epub/N/pgN.txt`), a few at a time.
   Leave out any that says it is copyrighted.
2. Read `build/new.txt`. Put decisions into `data/word-choices.txt` and run the program again.
3. Append the words to `data/cmudict-5k.txt`, and correct the numbers in its header.
4. `cyrius build programs/gen_cmudict.cyr build/gen_cmudict && ./build/gen_cmudict`. Do not cut its output short with a
   pipe (`| head`): it would stop before it writes the second module. `tests/static_dict.tcyr` notices.
5. Measure with texts that had no part in the choice: `./build/pick_words coverage build/other/*.txt`.

**Room left:** the words fill 29 of the 31 pieces the generator allows, so about 1,500 more fit. Beyond that the word data
needs the denser packing on the [roadmap](../development/roadmap.md).

## The texts

The numbers are Project Gutenberg's. The CMU dictionary was the one of 2026-12-30 (SHA-256 `81917843c7f4…`).

### Counted

- **Old fiction:** Pride and Prejudice (1342); The Adventures of Sherlock Holmes (1661); Dracula (345); The Adventures of Tom Sawyer, Complete (74); Great Expectations (1400); Treasure Island (120); The Time Machine (35); Little Women (514); Anne of Green Gables (45); The Secret Garden (113); The Wonderful Wizard of Oz (55); Peter Pan (16); The call of the wild (215); The Mysterious Affair at Styles (863); My man Jeeves (8164); Jane Eyre: An Autobiography (1260); Adventures of Huckleberry Finn (76).
- **1950s stories:** Little Fuzzy (18137); Star Surgeon (18492); The Fourth "R" (18602); Code Three (19111); Operation: Outer Space (18361); Plague Ship (16921); Rip Foster in Ride the Gray Planet (18139); Operation Terror (17870); The Lani People (2509); The Electronic Mind Reader: A Rick Brant Science-Adventure Story (28813); The Blue Ghost Mystery: A Rick Brant Science-Adventure Story (31589); The Flaming Mountain: A Rick Brant Science-Adventure Story (32038).
- **Presidents:** State of the Union Addresses, Harry S. Truman (5039); State of the Union Addresses, John F. Kennedy (5041); State of the Union Addresses, Richard M. Nixon (5043); State of the Union Addresses, Jimmy Carter (5045); State of the Union Addresses, George Bush (5047); State of the Union Addresses, George W. Bush (5049).
- **Science and computers:** Giant brains; or, Machines that think (68991); Atoms, Nature, and Man: Man-made Radioactivity in the Environment (48038); Worlds Within Worlds: The Story of Nuclear Energy, Volume 1 (of 3) (49819); Worlds Within Worlds: The Story of Nuclear Energy, Volume 3 (of 3) (49821); Significant Achievements in Space Bioscience 1958-1964 (40268); Voyager Encounters Jupiter (55975); Our Atomic World: The Story of Atomic Energy (66246); The Jargon File, Version 4.2.2, 20 Aug 2000 (3008).
- **Everyday and history:** School and Home Cooking (6912); Report of the President's Commission on the Assassination of President John F. Kennedy (58031); John Brown's Raid (56106); Fort Sumter: Anvil of War (55254); The Geologic Story of Arches National Park (51116); My Life and Work (7213); The Whitehouse Cookbook (1887) (13923).
- **NIST:** Digital Identity Guidelines, SP 800-63-4 and SP 800-63B-4, as text from `pages.nist.gov`.

### Only for measuring

- **Old fiction:** A Tale of Two Cities (98); Alice's Adventures in Wonderland (11); The war of the worlds (36); The Picture of Dorian Gray (174); The Hound of the Baskervilles (2852); The Wind in the Willows (289); The Jungle Book (236); The Secret Adversary (1155); The Great Gatsby (64317); Frankenstein; or, The modern Prometheus (84).
- **1950s stories:** The Time Traders (19145); Space Tug (18719); Null-ABC (18346); This World Is Taboo (18172); The Egyptian Cat Mystery: A Rick Brant Science-Adventure Story (31598).
- **Presidents:** State of the Union Addresses, Dwight D. Eisenhower (5040); State of the Union Addresses, Lyndon B. Johnson (5042); State of the Union Addresses, Gerald R. Ford (5044); State of the Union Addresses, Ronald Reagan (5046); State of the Union Addresses, Bill Clinton (5048).
- **Science and computers:** Computers—the machines we think with (72572); The Atom and the Ocean (66268); Worlds Within Worlds: The Story of Nuclear Energy, Volume 2 (of 3) (49820); Voyager 1 Encounters Saturn (56205); Atoms in Agriculture: Applications of Nuclear Science to Agriculture (Revised) (49036).
- **Everyday and history:** Everyday Foods in War Time (14066); Charlestown Navy Yard: Boston National Historical Park, Massachusetts (55010); Grand Teton: A Guide to Grand Teton National Park, Wyoming (55414); Pioneer Saturn Encounter (55695); Foods that will win the war and how to cook them (1918) (15464).
- **NIST:** SP 800-63C-4.
