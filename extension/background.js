const DEFAULT_BASE = 'https://manga.quentincorreia.nl';

// Same encoding as wuxia's openUrlRouteName: base64url of the UTF-8 bytes, no padding.
function base64Url(text) {
  const binary = String.fromCharCode(...new TextEncoder().encode(text));
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

async function openInWuxia(url, sourceTab) {
  if (!/^https?:\/\//.test(url ?? '')) return;
  const { base = DEFAULT_BASE } = await chrome.storage.sync.get('base');
  const target = `${base.replace(/\/+$/, '')}/#open/${base64Url(url)}`;
  chrome.tabs.create({ url: target, index: sourceTab ? sourceTab.index + 1 : undefined });
}

chrome.action.onClicked.addListener((tab) => openInWuxia(tab.url, tab));

chrome.runtime.onInstalled.addListener(() => {
  chrome.contextMenus.create({ id: 'link', title: 'Open link in wuxia', contexts: ['link'] });
  chrome.contextMenus.create({ id: 'page', title: 'Open page in wuxia', contexts: ['page'] });
});

chrome.contextMenus.onClicked.addListener((info, tab) =>
  openInWuxia(info.menuItemId === 'link' ? info.linkUrl : info.pageUrl, tab),
);
