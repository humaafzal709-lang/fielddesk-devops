import {addTask,toggle,visible} from './model.mjs';
const key = 'fielddesk.tasks.v1';
let tasks = JSON.parse(localStorage.getItem(key) || '[]');
let filter = 'All';
const form = document.querySelector('form');
const filters = document.querySelectorAll('nav button');
function save(next) {localStorage.setItem(key, JSON.stringify(next)); tasks=next; render();}
function render() {
  const list = document.querySelector('ul');
  list.replaceChildren();
  document.querySelector('#summary').textContent = tasks.filter(t=>!t.done).length+' open · '+tasks.filter(t=>t.done).length+' completed';
  for (const b of filters) b.setAttribute('aria-pressed', String((b.dataset.filter || b.textContent)===filter));
  for (const task of visible(tasks,filter)) {
    const row=document.createElement('li'), check=document.createElement('input'), title=document.createElement('span'), priority=document.createElement('small'), remove=document.createElement('button');
    check.type='checkbox'; check.checked=task.done; check.setAttribute('aria-label','Toggle '+task.title);
    check.onchange=()=>save(toggle(tasks,task.id)); title.textContent=task.title; priority.textContent=task.priority;
    remove.textContent='Delete'; remove.setAttribute('aria-label','Delete '+task.title); remove.onclick=()=>save(tasks.filter(t=>t.id!==task.id));
    row.classList.toggle('done',task.done); row.append(check,title,priority,remove); list.append(row);
  }
  document.querySelector('#empty').textContent=list.children.length?'':(tasks.length?'No tasks in this view.':'Your board is empty. Add your first task above.');
}
form.onsubmit=e=>{e.preventDefault(); try {save(addTask(tasks,form.elements.title.value,form.elements.priority.value,crypto.randomUUID())); form.reset(); form.elements.title.focus();} catch(error){document.querySelector('#summary').textContent=error.message;}};
for (const b of filters) b.onclick=()=>{filter=b.dataset.filter || b.textContent;render();};
render();
