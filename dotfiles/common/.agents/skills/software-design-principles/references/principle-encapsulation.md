<!-- markdownlint-disable MD013 -->

# Encapsulation

## Problem

Callers depend on internal state, private paths, cache files, incidental defaults, or mutation rules they do not own.

## Forces

- State should live with operations that maintain its invariants.
- Stable interfaces let internals change.
- Exposing too much surface area invites invalid mutations.

## When to Use

- Tests or callers write private fields directly.
- Config consumers rely on undocumented defaults.
- A module exports mutable collections it owns.
- Callers know cache file names or internal object shape.

## When Not to Use

- A value object is intentionally transparent.
- A getter adds no stability, validation, or abstraction.
- A stable test helper is clearer than a broad production API.

## Implementation Shape

- Reduce exported surface area.
- Move mutation behind operations that enforce invariants.
- Return copies or immutable views when needed.
- Make required configuration explicit.

## Pressure Example

```rust
pub struct Cart {
    pub items: Vec<CartItem>,
    pub total: Money,
}

fn add_to_cart(cart: &mut Cart, item: CartItem) {
    cart.total += item.subtotal();
    cart.items.push(item);
}
```

## Possible Refactoring

```rust
#[derive(Default)]
pub struct Cart {
    items: Vec<CartItem>,
}

impl Cart {
    pub fn add(&mut self, item: CartItem) -> Result<(), CartError> {
        if item.quantity == 0 {
            return Err(CartError::ZeroQuantity);
        }
        self.items.push(item);
        Ok(())
    }

    pub fn total(&self) -> Money {
        self.items.iter().map(CartItem::subtotal).sum()
    }
}
```

## Tests

- Adding invalid item is rejected.
- Total is derived from items and cannot drift.
- Callers cannot mutate internal items directly.

## Misuse Signals

- Getter/setter layers that expose the same mutable state.
- Hiding simple public DTO fields.
- Exposing internals just to simplify tests.
