# Day 5: Rhythmic Factory

The buttons are read from the `[...]` labels into a tagged union: append digits,
`*A`, `/A`, `A->B`, `oct` and `bksp`. Digit buttons (append, replace, `oct`)
are done on the number's decimal text: print it to a buffer, change the text,
and parse it back.

* **Part 1:** search outward from `0`, one press per round. Each round presses
  every button on every value from the round before. After three rounds, add up
  every distinct value seen.
* **Part 2:** there's no press limit now, but the screen shows at most four
  digits, so a press that would go past `9999` does nothing. That leaves at
  most 10 000 values, so a bit set of 10 000 entries marks what's been seen.
  Keep pressing buttons on newly reached values until no new ones turn up, then
  add up the marked values.

The example's Part 1 total (4268) and Part 2 total (35332647) are both tests.
