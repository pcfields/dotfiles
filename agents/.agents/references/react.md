# React and TypeScript

Code style for React components and hooks in TypeScript. Testing rules for
components are in the `tdd` skill.

## Props and argument types

- Give a component's props, and a function's or hook's options object, a
  named type alias declared just above it. Don't write the object type inline
  in the parameter list.
- Name it `XProps` for a component and `XArgs` for a function or hook. If
  the project already uses another suffix, follow it.
- Keep the destructuring in the signature, on one line when it fits.

```tsx
type OrderSummaryProps = {
    order: Order;
    onEdit: (id: string) => void;
};

export function OrderSummary({ order, onEdit }: OrderSummaryProps) {

type UseOrderEditArgs = {
    order: Order;
    onSaved?: (saved: Order) => void;
};

export function useOrderEdit({ order, onSaved }: UseOrderEditArgs) {
```
