# Day 2

The six colours `roygbv` sit on a wheel, and a pointer moves clockwise to each
colour in turn. A move to the colour it is already on counts as a full turn, so
every move is 1 to 6 steps:

`step = (target - pos + 5) % 6 + 1`

* **Part 1:** go through the colours in the given order and add up the steps.
* **Part 2:** the colours may be taken in any order, choosing greedily: count
  how many of each colour are left, and from the current position always go to
  the furthest colour that still has some left (try 6 steps, then 5, and so on).
  Each choice is a quick lookup in six counters, so it's linear in the input
  length.
