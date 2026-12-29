import {createServer} from 'vite';
import {createElement} from 'react';
import {renderToString} from 'react-dom/server';
import assert from 'node:assert/strict';
const server=await createServer({server:{middlewareMode:true,hmr:false},appType:'custom'});
try {
 const {default:App}=await server.ssrLoadModule('/src/App.jsx');
 globalThis.window={matchMedia:()=>({matches:true})};
 const html=renderToString(createElement(App));
 for(const label of ['BUILD 0.16.0','Clear ray','Blocked ray','Scoped sensitivity','Sight profile','Reduced motion','Last shot ID','001–016']){
  assert.ok(html.includes(label),'Missing control / label: '+label);
 }
 console.log('PASS: SSR component-tree render, control labels and milestone');
}finally{await server.close();delete globalThis.window;}
