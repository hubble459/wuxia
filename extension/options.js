const input = document.getElementById('base');
chrome.storage.sync.get('base').then(({ base }) => { if (base) input.value = base; });
document.getElementById('save').addEventListener('click', async () => {
  const base = input.value.trim();
  await (base ? chrome.storage.sync.set({ base }) : chrome.storage.sync.remove('base'));
  document.getElementById('status').textContent = 'Saved';
});
