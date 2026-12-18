<!-- markdownlint-disable MD013 -->

# Composition Over Inheritance

## Problem

Behavior reuse is hidden in parent classes, lifecycle hooks, or template chains that make variants fragile.

## Forces

- Shared behavior should be explicit at assembly points.
- Inheritance couples variants to base-class state and ordering.
- Delegation keeps reusable pieces small and testable.

## When to Use

- A subclass exists only to reuse helper code.
- Every new variant adds another override.
- Base-class defaults or hooks make changes risky.
- Config, CI, or script templates inherit side effects.

## When Not to Use

- The subtype relationship is real and stable.
- The local framework expects inheritance and the override surface is narrow.
- Delegation would create more moving parts than the hierarchy.

## Implementation Shape

- Extract shared behavior into focused collaborators.
- Pass collaborators through constructors or function parameters.
- Keep variant-specific decisions local.
- Expose a clear contract at the assembly point.

## Pressure Example

Here a default trait method plays the role of a base-class template. Each source must provide validation, and
switching parsers means overriding the whole workflow.

```rust
trait Importer {
    fn read(&mut self) -> Result<String, ImportError>;
    fn validate(&self, rows: &[Row]) -> Result<(), ImportError>;

    fn import(&mut self) -> Result<Vec<Row>, ImportError> {
        let rows = parse_csv(&self.read()?)?;
        self.validate(&rows)?;
        Ok(rows)
    }
}
```

## Possible Refactoring

```rust
fn import_rows(
    source: impl std::io::Read,
    parse: impl FnOnce(&str) -> Result<Vec<Row>, ImportError>,
    validate: impl FnOnce(&[Row]) -> Result<(), ImportError>,
) -> Result<Vec<Row>, ImportError> {
    let raw = std::io::read_to_string(source)?;
    let rows = parse(&raw)?;
    validate(&rows)?;
    Ok(rows)
}
```

## Tests

- Test `import_rows` with a byte slice and closures for parsing and validation.
- Test each source adapter separately.
- Verify adding a new source does not require changing parser or validator code.

## Misuse Signals

- Composition that creates many pass-through wrappers.
- Replacing a clear stable hierarchy with scattered callbacks.
- Collaborators that expose more state than the base class did.
