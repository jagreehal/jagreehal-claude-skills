# React Testable & Storybookable Examples

WRONG vs CORRECT patterns for prop-driven components, status hooks, MSW, and the component trio. Read when implementing or reviewing.

## Prop-driven components

```tsx
// WRONG — fetches and navigates itself
function TodoList() {
  const { data } = useTodosQuery();
  const navigate = useNavigate();
  return (
    <ul>
      {data?.map((t) => (
        <li key={t.id} onClick={() => navigate(`/todo/${t.id}`)}>{t.title}</li>
      ))}
    </ul>
  );
}

// CORRECT — props in, callbacks out
export interface TodoListProps {
  todos: Todo[];
  onToggle: (id: string, completed: boolean) => void | Promise<unknown>;
  onDelete: (id: string) => void | Promise<unknown>;
  updatingId?: string | null;
  errorById?: Record<string, string> | null;
}

export function TodoList({ todos, onToggle, onDelete, updatingId, errorById }: TodoListProps) {
  return (
    <ul role="list" aria-label="Todo list">
      {todos.map((todo) => (
        <TodoItem
          key={todo.id}
          todo={todo}
          onToggle={onToggle}
          onDelete={onDelete}
          isUpdating={updatingId === todo.id}
          error={errorById?.[todo.id]}
        />
      ))}
    </ul>
  );
}
```

## Explicit status + key factory

```tsx
export type ListStatus = "idle" | "loading" | "success" | "error";

export const todoKeys = {
  all: ["todos"] as const,
  lists: () => [...todoKeys.all, "list"] as const,
  list: (page: number, limit: number) => [...todoKeys.lists(), { page, limit }] as const,
};

export function useTodosQuery(page = 1, limit = 100) {
  return useQuery({
    queryKey: todoKeys.list(page, limit),
    queryFn: async () => {
      const result = await fetchTodosOffset(page, limit); // Result<T> — see result-types
      if (!result.ok) throw new Error(result.error.message);
      return result.data;
    },
  });
}
```

## Shared MSW failure injection

```ts
// GET /api/todos?fail=list      → 500
// header x-mock-error: update   → 500
// createTodoHandlers({ scenario: "deleteError" })
```

Stories and tests import the same `msw/fixtures` and `msw/handlers`. Reset the store between tests.

## Component trio stories

```tsx
import type { Meta, StoryObj } from "@storybook/react";
import { fn } from "@storybook/test";
import { TodoList, type TodoListProps } from "./TodoList";
import { defaultTodos } from "@/msw/fixtures";

const meta: Meta<TodoListProps> = { title: "Todo/TodoList", component: TodoList };
export default meta;
type Story = StoryObj<TodoListProps>;

export const Default: Story = { args: { todos: defaultTodos, onToggle: fn(), onDelete: fn() } };
export const Empty: Story = { args: { ...Default.args, todos: [] } };
export const WithError: Story = { args: { ...Default.args, errorById: { "2": "Failed to save" } } };
```

Export the props type; type stories from it (`Meta<TodoListProps>`), not `typeof Component`.

## Test-only provider

```tsx
export interface TodoContextValue {
  state: { todos: Todo[]; status: ListStatus; error: { message: string } | null };
  actions: {
    addTodo: (p: { title: string }) => Promise<Result<Todo>>;
    deleteTodo: (id: string) => Promise<Result<void>>;
  };
  meta: { isRefetching: boolean };
}

<TodoTestProvider initialTodos={defaultTodos} isLoading>
  <TodoScreen />
</TodoTestProvider>
```

Real and test providers implement the same `state` / `actions` / `meta` contract.
