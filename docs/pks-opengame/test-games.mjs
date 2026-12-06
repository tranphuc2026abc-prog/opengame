import assert from 'node:assert/strict';
import { existsSync } from 'node:fs';
import path from 'node:path';
import puppeteer from 'puppeteer-core';

const chrome = [process.env.CHROME_PATH, ...[process.env.ProgramFiles, process.env['ProgramFiles(x86)'], process.env.LOCALAPPDATA]
  .filter(Boolean).map(root => path.join(root,'Google','Chrome','Application','chrome.exe'))]
  .find(candidate => candidate && existsSync(candidate));
assert.ok(chrome, 'Chrome must be installed, or CHROME_PATH set.');
const browser = await puppeteer.launch({executablePath:chrome, headless:true});
try {
  for (const [slug,title,run] of [
    ['thu-thach-tin-hoc','Thử thách Tin học',async page => {
      for (const choice of [1,0,2,0,0,1,2,0,2,1]) {
        await page.click('#answers button:nth-child(' + (choice+1) + ')');
        await page.click('#next');
      }
      await page.waitForFunction(() => document.querySelector('#stats').textContent.includes('10/10'));
      await page.click('#reset');
      await page.waitForFunction(() => document.querySelector('#stats').textContent.includes('Câu 1/10'));
    }],
    ['giai-cuu-robot','Giải cứu Robot',async page => {
      await page.keyboard.press('ArrowUp');
      await page.waitForFunction(() => document.querySelector('#status').textContent.includes('Có tường'));
      for (const key of ['ArrowDown','ArrowDown','ArrowDown','ArrowRight']) await page.keyboard.press(key);
      await page.waitForFunction(() => document.querySelector('#stats').textContent.includes('Điểm 25'));
      await page.click('#retry');
      await page.waitForFunction(() => document.querySelector('#stats').textContent.includes('Điểm 0'));
    }],
    ['kham-pha-3d','Khám phá thế giới 3D',async page => {
      const pixels = () => document.querySelector('canvas').toDataURL();
      const before = await page.evaluate(pixels);
      await page.keyboard.down('ArrowUp');
      await page.waitForFunction(previous => document.querySelector('canvas').toDataURL() !== previous, {}, before);
      await page.keyboard.up('ArrowUp');
      await page.click('#reset');
      assert.equal(await page.evaluate(pixels),before);
    }]
  ]) {
    const page = await browser.newPage();
    const errors = [];
    page.on('pageerror', error => errors.push(error.message));
    page.on('console', message => { if (message.type() === 'error') errors.push(message.text()); });
    const html = await import('node:fs/promises').then(fs => fs.readFile(new URL('./games/'+slug+'/index.html',import.meta.url),'utf8'));
    await page.setContent(html);
    assert.equal(await page.title(),title);
    assert.ok(await page.evaluate(() => document.documentElement.lang === 'vi'));
    await run(page);
    assert.deepEqual(errors,[]);
    console.log('Passed browser smoke test:',slug);
    await page.close();
  }
} finally {
  await browser.close();
}
