import {cpSync,mkdirSync,writeFileSync} from 'node:fs';
mkdirSync('dist',{recursive:true});
cpSync('web','dist',{recursive:true});
writeFileSync('dist/.nojekyll','');
writeFileSync('dist/health.json',JSON.stringify({status:'ok',revision:process.env.REVISION || 'local'}));
