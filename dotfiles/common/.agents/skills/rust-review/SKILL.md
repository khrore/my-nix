---
name: rust-review
description: >-
  Use when reviewing Rust code, a diff, or an API for correctness, soundness,
  compatibility, or maintainability. Look for concrete ways a promised
  guarantee can fail, rather than grading use of Rust idioms.
---

# Rust Review

What can a caller do that the implementation assumes they won't? Look for a
small counterexample to the intended behavior. The most useful one may be
perfectly idiomatic, safe Rust.

For example, `Sorted<T>` might check the order on construction, then expose
`&mut [T]`. A caller can `swap(0, 1)` on `[1, 2]` and invalidate the assumption
behind binary search. The issue is the unrestricted mutation, not the choice
of sorting algorithm. A narrow operation that preserves order may be enough.

## Where might the promise break?

Follow the paths relevant to the change, not a fixed checklist.

- **Alternate paths.** Can a conversion, derived implementation, deserializer,
  or mutable view bypass the rule enforced on the usual path? Can an error
  conversion erase a distinction the caller needs to recover?
- **Interrupted work.** What remains visible on early return, panic, or a
  dropped future? Ownership of a guard may release a lock without undoing a
  partial change. Consider what a retry or another task could observe.
- **Safety boundaries.** For `unsafe` code, what establishes each safety
  precondition and keeps it true? Consider safe callers, aliasing, lifetimes,
  and thread transfer where relevant. A passing test cannot prove soundness.
- **Downstream use.** Would a supported caller still compile and behave the
  same? A private field can change `Send` or `Sync`; a blanket implementation
  can conflict with downstream implementations. Weigh new abstractions by
  what they simplify for real users.

## What would settle the question?

Support a finding with a reachable example, the consequence, and a focused
way to verify or fix it. For a compile-time promise, a valid use beside a
rejected one helps distinguish the intended error from an unrelated failure.
For runtime behavior, exercise the boundary where the assumption can break.
Separate demonstrated defects from open questions and optional improvements.
A simpler design that keeps the promise is a good outcome.
