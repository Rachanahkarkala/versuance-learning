import ReactMarkdown from 'react-markdown';
import remarkGfm from 'remark-gfm';

// Renders lesson notes written in Markdown (headings, lists, tables, > tips, links).
// Raw HTML inside the notes is NOT rendered (react-markdown ignores it), so lesson text cannot inject scripts.
export default function Markdown({ children }) {
  return (
    <div className="prose">
      <ReactMarkdown
        remarkPlugins={[remarkGfm]}
        components={{
          a: ({ node, ...props }) => <a {...props} target="_blank" rel="noopener noreferrer" />,
          table: ({ node, ...props }) => (
            <div className="table-wrap">
              <table {...props} />
            </div>
          ),
        }}
      >
        {children || ''}
      </ReactMarkdown>
    </div>
  );
}
