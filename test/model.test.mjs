import test from 'node:test';
import assert from 'node:assert/strict';
import {addTask,toggle,visible} from '../web/model.mjs';
const initial=addTask([], '  Ship release  ','High','t1');
test('creates a trimmed open task',()=>assert.deepEqual(initial,[{id:'t1',title:'Ship release',priority:'High',done:false}]));
test('rejects empty, oversized and invalid priority input',()=>{for(const title of [' ','x'.repeat(121)]) assert.throws(()=>addTask([],title,'Normal','1'));assert.throws(()=>addTask([],'title','Urgent','1'));});
test('completion and filters preserve original state',()=>{const done=toggle(initial,'t1');assert.equal(initial[0].done,false);assert.deepEqual(visible(done,'Open'),[]);assert.deepEqual(visible(done,'Done'),done);assert.deepEqual(visible(toggle(done,'t1'),'Open'),initial);});
test('high priority view excludes normal tasks',()=>assert.deepEqual(visible(addTask(initial,'Read report','Normal','t2'),'High'),initial));
