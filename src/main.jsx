import React from 'react';
import { createRoot } from 'react-dom/client';
import './style.css';

function App() {
  return <main><h1>React + OCI</h1><p>Página inicial de la práctica.</p></main>;
}

createRoot(document.getElementById('root')).render(<App />);
