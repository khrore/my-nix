<!-- markdownlint-disable MD013 -->

# KISS

## Problem

The implementation is harder to inspect, debug, or repair than the requirement justifies.

## Forces

- Simple designs fail in obvious places.
- Extra layers create hidden behavior and ownership ambiguity.
- A small abstraction can still be justified when it removes real complexity.

## When to Use

- A generator, hook, framework, or registry handles a small fixed case.
- Control flow crosses code, templates, scripts, and config without one owner.
- Special cases accumulate around unnormalized inputs.
- Meta-programming hides simple data transformation.

## When Not to Use

- A boundary protects a real invariant, security rule, transaction, or dependency direction.
- A small helper clearly removes drift.
- The local framework convention is simple for maintainers.

## Implementation Shape

- Normalize inputs early.
- Use direct data flow and explicit dependencies.
- Collapse layers that do not reduce complexity.
- Prefer boring language constructs before clever automation.

## Pressure Example

The only requirement is to parse a finite number.

```rust
fn parse_value(input: &str) -> Result<f64, &'static str> {
    Pipeline::from_env()?
        .with_default_transforms()
        .load_steps("./steps")?
        .run(input)
}
```

## Possible Refactoring

```rust
fn parse_value(input: &str) -> Result<f64, &'static str> {
    match input.trim().parse::<f64>() {
        Ok(value) if value.is_finite() => Ok(value),
        _ => Err("expected a finite number"),
    }
}
```

## Tests

- Accept `"42"` and reject malformed input, `NaN`, and infinity.
- Verify removed layers had no behavior that needs replacement.
- Add a regression test for the actual requirement, not the old mechanism.

## Misuse Signals

- Using KISS to remove necessary validation.
- Rejecting an abstraction that protects a volatile dependency.
- Inlining everything until ownership becomes unclear.
