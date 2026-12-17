# Property-based testing

Part of skill `testing-conventions`, «Property-based testing».

When a criterion has an invariant, a parser or a round trip, add a property test to the example cases; it doesn't replace them.

| Criterion | Example property |
|---|---|
| Invariant | For any valid input, X always holds |
| Parser | With any input it doesn't blow up, and it rejects the invalid one |
| Round trip | `decode(encode(x)) == x` |

- Use the library the repo already has (e.g. FsCheck, Hypothesis, fast-check). If there is none, recommend one in the delivery; don't install it.
- Generators respect the real data contract, as in the other tests.
- Fixed or reproducible seed: on failure, the result carries the seed or the minimal case to repeat it.
