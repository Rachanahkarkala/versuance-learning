'use client';

// A submit button that asks "are you sure?" first. Use inside a <form action={serverAction}>.
export default function ConfirmButton({ message = 'Are you sure?', className = 'btn btn-danger btn-sm', children }) {
  return (
    <button
      className={className}
      onClick={(e) => {
        if (!window.confirm(message)) e.preventDefault();
      }}
    >
      {children}
    </button>
  );
}
