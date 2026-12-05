# Day 4

Each line is a colour code that repeats a shorter program over and over. A `?`
can be any colour. The task is to find the shortest program that could have
made the code.

Try each period `p = 1, 2, 3, …` and keep the first one that fits. A period
fits when, for every offset `0..p`, all the known (non-`?`) colours at
positions `offset, offset + p, offset + 2p, …` are the same. If nothing shorter
works, the whole code is the program.

* **Part 1:** find the shortest program for each line and add them up.
* **Part 2:** remove the line breaks so the whole document is one long code,
  then find its shortest program.

Checking a period touches every character once, so the worst case is about n²
for a code of length n. That's still fast here.
