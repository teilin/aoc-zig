# Day 3

Count the squares whose four corners are all trees (`#`) in the grid.

Every square is found from one corner `(x, y)` and its side vector `(a, b)`.
Turning that vector 90° gives the other corners:

* `(x + a, y + b)`
* `(x + a - b, y + b + a)`
* `(x - b, y + a)`

A square has four side vectors (one per rotation). Only one of them has
`a ≥ 1` and `b ≥ 0`, so limiting the search to those counts each square exactly
once.

* **Part 1:** squares lined up with the grid, so only `b = 0`.
* **Part 2:** squares at any angle, so try every `b` that can still fit.

Points outside the grid count as empty. The work is about
trees × size², which is fast for these grids.
