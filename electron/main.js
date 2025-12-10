const { app, BrowserWindow, ipcMain, dialog } = require('electron');
const path = require('path');

function createWindow() {
  const mainWindow = new BrowserWindow({
    width: 1200,
    height: 800,
    webPreferences: {
      nodeIntegration: false,
      contextIsolation: true,
      preload: path.join(__dirname, 'preload.js'),
    },
  });

  // Prefer the offline index (if available) which points to local assets
  let indexPath = path.join(__dirname, '..', 'web', 'index.offline.html');
  if (!require('fs').existsSync(indexPath)) {
    indexPath = path.join(__dirname, '..', 'web', 'index.html');
  }
  mainWindow.loadFile(indexPath);
}

app.whenReady().then(createWindow);

app.on('window-all-closed', function () {
  if (process.platform !== 'darwin') app.quit();
});

app.on('activate', function () {
  if (BrowserWindow.getAllWindows().length === 0) createWindow();
});

// Determine if we should auto-save files without asking the user.
const AUTO_SAVE = (process.env.AUTO_SAVE || '').toString().toLowerCase() === 'true' || (process.env.AUTO_SAVE || '') === '1'
const AUTO_SAVE_DIR = process.env.AUTO_SAVE_DIR || path.join(__dirname, '..', 'discharges')

// IPC handlers for saving files
ipcMain.handle('save-text', async (event, { text, defaultName }) => {
  const win = BrowserWindow.getFocusedWindow();
  const defaultFolder = AUTO_SAVE_DIR || path.join(__dirname, '..', 'discharges');
  if (!require('fs').existsSync(defaultFolder)) require('fs').mkdirSync(defaultFolder, { recursive: true });
  let filePath = path.join(defaultFolder, (defaultName || 'discharge.txt'));
  if (!AUTO_SAVE) {
    const { canceled, filePath: f } = await dialog.showSaveDialog(win, {
      defaultPath: filePath,
      filters: [ { name: 'Text', extensions: ['txt', 'text'] }, { name: 'All Files', extensions: ['*'] } ]
    });
    if (canceled || !f) return { cancelled: true };
    filePath = f;
  }
  const fs = require('fs');
  fs.writeFileSync(filePath, text, 'utf8');
  return { cancelled: false, filePath };
});

ipcMain.handle('save-pdf', async (event, { html, defaultName }) => {
  const win = BrowserWindow.getFocusedWindow();
  const defaultFolderPdf = AUTO_SAVE_DIR || path.join(__dirname, '..', 'discharges');
  if (!require('fs').existsSync(defaultFolderPdf)) require('fs').mkdirSync(defaultFolderPdf, { recursive: true });
  let filePath = path.join(defaultFolderPdf, (defaultName || 'discharge.pdf'));
  if (!AUTO_SAVE) {
    const { canceled, filePath: f } = await dialog.showSaveDialog(win, {
      defaultPath: filePath,
      filters: [ { name: 'PDF', extensions: ['pdf'] }, { name: 'All Files', extensions: ['*'] } ]
    });
    if (canceled || !f) return { cancelled: true };
    filePath = f;
  }

  // Create a hidden BrowserWindow to render the HTML and print to PDF
  const bw = new BrowserWindow({ show: false, webPreferences: { offscreen: true } });
  bw.loadURL('data:text/html;charset=utf-8,' + encodeURIComponent(html));
  await new Promise((resolve) => bw.webContents.once('did-finish-load', resolve));
  try {
    const pdfBuffer = await bw.webContents.printToPDF({ printBackground: true, margins: { marginType: 1 } });
    const fs = require('fs');
    fs.writeFileSync(filePath, pdfBuffer);
    bw.close();
    return { cancelled: false, filePath };
  } catch (err) {
    bw.close();
    throw err;
  }
});
