# TypeScript

Type-modeling and boundary rules for `.ts` and `.tsx` files. For React
component/hook prop and arg conventions, also read `~/.agents/references/react.md`.

Make the compiler reject impossible states, mismatched primitives and
unhandled variants. Validate once where data crosses a system boundary; trust
the types inside.

## Rules

| Rule | Guideline |
|---|---|
| Discriminated unions | Model mutually exclusive states with a shared literal discriminant (`kind`, `type`, `tag`). No boolean + optional-field bags. |
| Branded types | Brand semantic primitives (`string & { readonly __brand: "UserId" }`) when mixing them up is a real bug. Validate once at the boundary via a verifying type guard (`input is UserId`), never with `as`. |
| Constructive modeling | Shape data so illegal values can't be constructed (`[T, ...T[]]` for non-empty, `[T, T][]` for pairs, `start` + `durationMs` for a range). |
| Simplest total type | Keep `T[]` when every operation on it is total (`reduce`, `map`). Strengthen to `NonEmpty<T>` (or return `T \| undefined`) only when the loose type forces `!`, `arr[0] as T`, or a "should never happen" throw. |
| `unknown` over `any` | External data (`JSON.parse`, HTTP/RPC payloads, env vars, files, DB rows, IPC) starts as `unknown` and is parsed before use. |
| Schemas before hand-rolled guards | Use the repo's existing runtime schema library (e.g. Zod) and derive the TypeScript type (`z.infer`) rather than maintaining a schema, interface and guard that can drift. Don't add a new schema dependency for one guard. |
| No `as` casts | Every `as` hides a runtime crash. Fix the root cause instead: add a discriminant, narrow a wide source, parse at the boundary, or use `satisfies`. |
| Narrowing hierarchy | Prefer in order: discriminant `switch`/`if` > `in` > `typeof`/`instanceof` > verifying type guard > `as` (last resort, only after validation). |
| Verifying type guards | Name guards `isX` / `hasX` and actually verify the claim. A lying guard is worse than `as`. |
| Exhaustiveness | In `default` arms, assign to `never` (`const _exhaustive: never = x;`) so adding a union variant fails the build. |
| `satisfies` over `as` | Validates a value against a type without widening its literal types. |
| Boundary validation | Parse raw data into domain types at the edge (CLI, HTTP, config, DB, external APIs). Don't re-validate deep in pure calculations. |
| Derive from authoritative schemas | Derive from generated types (OpenAPI, GraphQL, protobuf, DB) with `Pick`, `Omit`, `Parameters`, `ReturnType`, `Awaited` and `typeof` instead of hand-rolling parallel interfaces. |

## Patterns

### Discriminated unions

```ts
// Don't: contradictory states compile
type DiffState = { loading: boolean; diff?: GitDiff; error?: string };

// Do: impossible states can't be represented
type DiffState =
  | { kind: "loading" }
  | { kind: "ready"; diff: GitDiff }
  | { kind: "error"; error: string };
```

### Branded types

```ts
type OrderId = string & { readonly __brand: "OrderId" };

function isOrderId(input: string): input is OrderId {
  return isUuid(input);
}

function parseOrderId(input: string): OrderId {
  if (!isOrderId(input)) throw new Error(`Invalid order id: ${input}`);
  return input;
}
```

### Constructive modeling and simplest total type

```ts
type NonEmpty<T> = [T, ...T[]];

// Keep T[] when total:
function sum(xs: number[]): number {
  return xs.reduce((a, b) => a + b, 0);
}

// Strengthen when T[] forces `!` or an impossible throw:
function newest(sessions: NonEmpty<Session>): Session {
  return sessions[0];
}
```

### Schemas before hand-rolled guards

```ts
const UserSchema = z.object({
  id: z.string().uuid(),
  role: z.enum(["admin", "member"]),
});

type User = z.infer<typeof UserSchema>;

function parseUser(input: unknown): User {
  return UserSchema.parse(input);
}
```

When the type comes first, annotate the schema (`const UserSchema: z.ZodType<User> = ...`) so the compiler rejects a schema that proves less than the type. Use `safeParse` when invalid input is an expected branch.

### Exhaustiveness

```ts
function area(shape: Shape): number {
  switch (shape.kind) {
    case "circle":
      return Math.PI * shape.radius ** 2;
    case "rect":
      return shape.width * shape.height;
    default: {
      const _exhaustive: never = shape;
      return _exhaustive;
    }
  }
}
```

### `satisfies` over `as`

```ts
// Validates against Config while keeping literal types ("dark", 3)
const config = { theme: "dark", cols: 3 } satisfies Config;
```
