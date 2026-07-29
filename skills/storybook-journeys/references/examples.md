# Storybook Journey Examples

WRONG vs CORRECT patterns for journey stories, fixtures, and selectors. Read when authoring or reviewing journeys.

## WRONG: Atomic component stories as a journey

```tsx
export const Primary: Story = { args: { label: 'Submit', variant: 'primary' } }
export const Loading: Story = { args: { label: 'Submit', loading: true } }
```

## CORRECT: Full user flow with MSW + play

```tsx
export const HappyPath: Story = {
  parameters: {
    msw: {
      handlers: [
        http.post('/api/signup', () => HttpResponse.json({ success: true })),
      ],
    },
  },
  play: async ({ canvasElement }) => {
    const canvas = within(canvasElement)
    await userEvent.type(canvas.getByLabelText('Email'), 'user@example.com')
    await userEvent.type(canvas.getByLabelText('Password'), 'SecurePass123!')
    await userEvent.click(canvas.getByRole('button', { name: 'Sign Up' }))
    await waitFor(() => {
      expect(canvas.getByText('Welcome!')).toBeInTheDocument()
    })
  },
}
```

## WRONG: Inline duplicated mock payloads

```tsx
http.get('/api/user', () =>
  HttpResponse.json({ id: '123', name: 'John', email: 'john@test.com', role: 'admin' }),
)
```

## CORRECT: Centralized typed fixtures

```tsx
// fixtures.ts
export const mockUser: User = {
  id: '123',
  name: 'John Doe',
  email: 'john@example.com',
  role: 'admin',
}

http.get('/api/user', () => HttpResponse.json(mockUser))
```

## WRONG: Brittle CSS selectors

```tsx
const submitBtn = canvasElement.querySelector('.btn-primary.submit-form')
await userEvent.click(submitBtn!)
```

## CORRECT: Role/label queries

```tsx
const canvas = within(canvasElement)
await userEvent.click(canvas.getByRole('button', { name: 'Submit' }))
```
