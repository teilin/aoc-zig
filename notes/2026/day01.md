# Day 1

The input is one ID per line. Count how often each ID appears with a hash map
(ID → count), then keep a running top 3 while walking the map once. No sorting
is needed.

* **Part 1:** multiply the three most common IDs.
* **Part 2:** multiply the three least common IDs.

Both parts share the counting step. Only the comparison used for the top 3
changes.
