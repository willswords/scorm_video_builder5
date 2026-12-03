// SCORM Video Builder extension: the toolbar button opens the builder in a tab, or switches to it if
// it's already open. No permissions are needed: the builder is the extension's own page.
const BUILDER = chrome.runtime.getURL('builder.html');

async function openBuilder() {
  try {
    const open = await chrome.runtime.getContexts({ contextTypes: ['TAB'], documentUrls: [BUILDER] });
    if (open.length) {
      await chrome.tabs.update(open[0].tabId, { active: true });
      await chrome.windows.update(open[0].windowId, { focused: true });
      return;
    }
  } catch (e) { /* fall through and open a new tab */ }
  await chrome.tabs.create({ url: BUILDER });
}

chrome.action.onClicked.addListener(openBuilder);

// Open it once right after installing, so people see where it is
chrome.runtime.onInstalled.addListener(({ reason }) => {
  if (reason === 'install') openBuilder();
});
