# React Development Examples

WRONG vs CORRECT patterns for Container/View, handlers/deps, and accessibility. Read when implementing or reviewing components.

## Container/View

### WRONG: Coupled component

```tsx
// UserProfile.tsx — untestable, can't render in Storybook
function UserProfile() {
  const { id } = useParams();
  const router = useRouter();
  const { data, isLoading } = useQuery(['user', id], () => fetchUser(id));
  if (isLoading) return <Spinner />;
  return (
    <div>
      <h1>{data.name}</h1>
      <button onClick={() => router.push(`/users/${id}/edit`)}>Edit</button>
    </div>
  );
}
```

### CORRECT: Container/View split

```tsx
// UserProfileView.tsx — pure presentation
type UserProfileViewProps = {
  user: User;
  handlers: { onEdit: () => void; onDelete: () => void };
};

export function UserProfileView({ user, handlers }: UserProfileViewProps) {
  return (
    <div>
      <h1>{user.name}</h1>
      <button onClick={handlers.onEdit}>Edit</button>
      <button onClick={handlers.onDelete}>Delete</button>
    </div>
  );
}

// UserProfileContainer.tsx — framework boundary
'use client';
import { useParams, useRouter } from 'next/navigation';

export function UserProfileContainer() {
  const { id } = useParams<{ id: string }>();
  const router = useRouter();
  const { data: user, isLoading, error } = useUserQuery(id);
  const handlers = {
    onEdit: () => router.push(`/users/${id}/edit`),
    onDelete: () => deleteUserMutation.mutate(id),
  };
  if (isLoading) return <UserProfileSkeleton />;
  if (error) return <ErrorState error={error} />;
  if (!user) return <EmptyState message="User not found" />;
  return <UserProfileView user={user} handlers={handlers} />;
}
```

| Benefit | How |
|---------|-----|
| Storybook works | View has no framework imports |
| Testing is easy | Mock handlers, not routers |
| Framework migration | Only rewrite Containers |
| Type safety | Props are explicit contracts |

## handlers vs deps

| Prop Type | Purpose | Example |
|-----------|---------|---------|
| `handlers` | User-initiated actions | `onEdit`, `onDelete`, `onSubmit` |
| `deps` | Platform/environment capabilities | `getInitialValue`, `storage`, `analytics` |

```tsx
type ProductCardProps = {
  product: Product;
  handlers: { onAddToCart: () => void; onViewDetails: () => void };
  deps?: { trackEvent?: (name: string) => void };
};

function ProductCard({ product, handlers, deps }: ProductCardProps) {
  const handleAddToCart = () => {
    deps?.trackEvent?.('add_to_cart');
    handlers.onAddToCart();
  };
  return (
    <article>
      <h2>{product.name}</h2>
      <button onClick={handleAddToCart}>Add to Cart</button>
      <button onClick={handlers.onViewDetails}>View Details</button>
    </article>
  );
}
```

## Accessibility

### WRONG

```tsx
<div onClick={handleAction}>Click me</div>
```

### CORRECT

```tsx
<button onClick={handleAction} aria-label="Add item to cart">
  Add to Cart
</button>
```
