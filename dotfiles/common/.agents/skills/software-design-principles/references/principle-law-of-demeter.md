<!-- markdownlint-disable MD013 -->

# Law of Demeter

## Problem

Code reaches through nested collaborators or skips layers, coupling callers to internals owned elsewhere.

## Forces

- Ownership boundaries matter more than dot counts.
- Deep traversal makes internal shape public by accident.
- Simple immutable data can be fine to traverse when it is the contract.

## When to Use

- Callers navigate `service.client.config.token` or similar chains.
- A UI reads database-shaped internals.
- Scripts rely on private cache paths.
- Changing an inner object shape breaks distant callers.

## When Not to Use

- The traversed data is a public immutable DTO.
- A local transformation owns the entire data shape.
- A wrapper would only add pass-through methods.

## Implementation Shape

- Move traversal logic next to the data owner.
- Expose a narrow query or value from the boundary.
- Pass stable values instead of rich objects.
- Use facades only when they reduce real coupling.

## Pressure Example

```rust
fn can_retry(context: &RequestContext) -> bool {
    context.attempt < context.http.client.config.retry.policy.max_attempts
}
```

## Possible Refactoring

Have the configuration owner supply a `RetryPolicy`. The caller only needs `policy.allows(attempt)`.

```rust
struct RetryPolicy {
    max_attempts: u32,
}

impl RetryPolicy {
    fn allows(&self, attempt: u32) -> bool {
        attempt < self.max_attempts
    }
}
```

## Tests

- Test retry behavior without constructing HTTP client internals.
- Verify the config owner maps nested config into `RetryPolicy`.
- Add a regression test for policy changes at the boundary.

## Misuse Signals

- Counting dots instead of ownership crossings.
- Creating pass-through wrappers for plain data.
- Hiding needed data behind an anemic facade.
