<!-- markdownlint-disable MD013 -->

# Single Choice

## Problem

Supported modes, variants, providers, feature flags, or enum-like options are duplicated across the codebase.

## Forces

- Split choice logic drifts.
- Unsupported combinations appear when validation, dispatch, docs, and tests disagree.
- A readable authoritative map can be simpler than a registry.

## When to Use

- Provider names appear in CLI parsing, docs, dispatch, and tests separately.
- Adding a mode requires editing many switch statements.
- Validation allows choices that dispatch cannot handle.
- Feature flags are interpreted differently by layers.

## When Not to Use

- A local two-case branch is the only consumer.
- A registry hides a small authoritative map.
- Different bounded contexts intentionally use different option sets.

## Implementation Shape

- Keep the exhaustive list in one source.
- Derive labels, validation, dispatch, docs, and tests from that source where practical.
- Centralize mode selection at a clear boundary.

## Pressure Example

```rust
const CLI_PROVIDERS: &[&str] = &["openai", "local"];
const HELP: &str = "Providers: openai, local, mock";

fn create_provider(name: &str) -> Option<Provider> {
    match name {
        "openai" => Some(Provider::openai()),
        "anthropic" => Some(Provider::anthropic()),
        _ => None,
    }
}
```

## Possible Refactoring

```rust
const PROVIDERS: &[(&str, fn() -> Provider)] =
    &[("openai", Provider::openai), ("local", Provider::local)];

fn create_provider(name: &str) -> Option<Provider> {
    PROVIDERS
        .iter()
        .find(|(key, _)| *key == name)
        .map(|(_, create)| create())
}

fn help_text() -> String {
    let names: Vec<_> = PROVIDERS.iter().map(|(name, _)| *name).collect();
    format!("Providers: {}", names.join(", "))
}
```

## Tests

- Every documented provider can be constructed.
- Unsupported provider names fail validation.
- Adding a provider changes one authoritative map.

## Misuse Signals

- Global registries with unclear ownership.
- Centralizing choices that belong to different contexts.
- Duplicating the source of truth in generated files without checks.
