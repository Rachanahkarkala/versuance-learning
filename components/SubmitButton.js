'use client';

import { useFormStatus } from 'react-dom';

// A button for <form action={serverAction}> that shows "working" the instant it is clicked,
// so the page never feels frozen while the server does its job.
export default function SubmitButton({ children, pendingText = 'Please wait…', className = 'btn btn-primary', ...rest }) {
  const { pending } = useFormStatus();
  return (
    <button className={className} disabled={pending} aria-busy={pending} {...rest}>
      {pending ? pendingText : children}
    </button>
  );
}
