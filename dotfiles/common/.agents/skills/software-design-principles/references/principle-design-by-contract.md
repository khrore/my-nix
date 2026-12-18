<!-- markdownlint-disable MD013 -->

# Design by Contract

## Problem

Inputs, outputs, invariants, side effects, or failure modes are implicit at a public boundary.

## Forces

- Invalid states are cheapest to reject before side effects.
- Adapters and variants must preserve the same guarantees.
- Executable contracts are stronger than comments.

## When to Use

- A function writes before validating input.
- Callers guess whether null, empty, or partial values are allowed.
- Adapters fail differently for the same contract.
- A refactor can break invariants silently.

## When Not to Use

- Internal calls are already protected by a validated boundary.
- The type system fully encodes the constraint.
- Repeated runtime checks would add noise without extra safety.

## Implementation Shape

- Validate preconditions at the boundary.
- Encode invariants with types, schemas, assertions, or guard clauses.
- Define deterministic failure behavior.
- Test postconditions and important invalid cases.

## Pressure Example

```rust
fn create_account(store: &mut Store, input: AccountInput) -> Result<Account, Error> {
    store.audit("create-account")?;
    store.insert(input.email.to_lowercase(), input.plan)
}
```

## Possible Refactoring

`Email` validates and normalizes its input. `Plan` accepts only supported plans. Both implement `FromStr`.

```rust
fn create_account(store: &mut Store, input: AccountInput) -> Result<Account, Error> {
    let email = input.email.parse::<Email>()?;
    let plan = input.plan.parse::<Plan>()?;

    store.audit("create-account")?;
    store.insert(email, plan)
}
```

## Tests

- Invalid email fails before audit and database writes.
- Unsupported plan returns the documented error.
- Successful create stores normalized email.

## Misuse Signals

- Contracts documented only in comments.
- Validation duplicated deep inside every helper.
- Adapters that throw incompatible errors.
