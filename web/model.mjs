export function addTask(tasks, title, priority, id) {
  const clean = title.trim();
  if (!clean || clean.length > 120) throw new Error('Use a title between 1 and 120 characters.');
  if (!['Normal','High'].includes(priority)) throw new Error('Unknown priority.');
  return [...tasks, {id, title:clean, priority, done:false}];
}
export function toggle(tasks, id) {
  return tasks.map(task => task.id === id ? {...task, done:!task.done} : task);
}
export function visible(tasks, filter) {
  return tasks.filter(task => filter === 'All' || (filter === 'High' ? task.priority === 'High' : filter === 'Done' ? task.done : !task.done));
}
