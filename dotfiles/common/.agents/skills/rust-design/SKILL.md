---
name: rust-design
description: >-
  Use when designing or refactoring Rust APIs, data models, or component
  boundaries where ownership, valid states, trait relationships, or runtime
  constraints affect the design. Not needed for routine implementation edits.
---

# Rust Design

What should a caller be able to rely on without reading the implementation?
Consider a natural call and a plausible mistake. A good interface makes the
first easy to understand and the second hard to express or easy to diagnose.

## Where does the guarantee come from?

- **Representation.** A newtype can distinguish otherwise interchangeable
  values. A private constructor alone cannot protect an invariant if other
  construction or mutation paths bypass it. An enum can express which facts
  belong together when the possibilities are known.
- **Ownership.** A borrow lets the caller retain the value. Taking ownership
  can express a handoff or a one-use operation. When order matters, returning
  a different type may make the next legal operation obvious. An ordinary
  runtime state machine may be clearer when the next state depends on input.
- **Relationships.** Which choices are independent, and which follow from
  another choice? In `I: IntoIterator, C: Extend<I::Item>`, the iterable
  determines the item type and the collection must accept it. The caller
  need not coordinate a separate item type. Existing traits often express
  the whole relationship.
- **Limits of static knowledge.** A marker such as `PhantomData<Unit>` can
  distinguish units without storing one. It cannot verify a unit read from
  a file. Choose the marker for the relationship it models; its form affects
  variance, auto traits, and drop checking. Facts that can change externally
  need a check or a resource that keeps them true for as long as needed.

## What does the abstraction cost its users?

Compare the call sites, error paths, and likely changes with the simplest
concrete alternative. A useful abstraction removes a real burden, even if its
implementation is intricate. If it only moves complexity into callers' bounds,
lifetimes, or diagnostics, a local function or concrete type may serve better.
Let the project's supported environments and compatibility promises guide
that tradeoff.
