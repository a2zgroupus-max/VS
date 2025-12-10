const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('electronAPI', {
  saveText: async (text, defaultName) => {
    return await ipcRenderer.invoke('save-text', { text, defaultName });
  },
  savePdfFromHtml: async (html, defaultName) => {
    return await ipcRenderer.invoke('save-pdf', { html, defaultName });
  }
});