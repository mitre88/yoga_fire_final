const { chromium } = require('/Users/dr.alexmitre/.gemini/antigravity/scratch/openclaw/node_modules/.pnpm/playwright@1.58.1/node_modules/playwright');
const APP_ID = '6760271451';

(async () => {
  const browser = await chromium.launch({ headless: false });
  const context = await browser.newContext();
  const page = await context.newPage();

  page.on('dialog', async (dialog) => {
    console.log('Dialog dismissed:', dialog.type());
    await dialog.accept();
  });

  console.log('Opening App Store Connect privacy page...');
  await page.goto('https://appstoreconnect.apple.com/apps/' + APP_ID + '/appPrivacy');
  
  await page.waitForTimeout(300000); // Keep open 5 minutes
  await browser.close();
})();
