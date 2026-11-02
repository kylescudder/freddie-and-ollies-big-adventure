import { test, expect, type Page } from '@playwright/test';
async function move(page:Page,key:string,ms:number){await page.keyboard.down(key);await page.clock.runFor(ms);await page.keyboard.up(key);await page.clock.runFor(40)}
test.beforeEach(async({page})=>{await page.clock.install();await page.goto('/');await expect(page.getByRole('heading',{name:'Small paws. Big adventure.'})).toBeVisible()});
test('both cats must cooperate to unlock the key and finish the room',async({page})=>{
 const errors:string[]=[];page.on('pageerror',e=>errors.push(e.message));
 await page.keyboard.press('e');await page.clock.runFor(50);
 await expect(page.getByTestId('objective')).toHaveText('Stand on both paw switches together.');
 await move(page,'a',900);await move(page,'w',367);
 await expect(page.getByTestId('objective')).toHaveText('Stand on both paw switches together.');
 await move(page,'ArrowRight',967);await move(page,'ArrowUp',500);
 await expect(page.getByTestId('objective')).toHaveText('Pick up the golden key by the cabinet.');
 await page.keyboard.press('e');await page.clock.runFor(50);
 await expect(page.getByTestId('objective')).toHaveText('Pick up the golden key by the cabinet.');
 await move(page,'d',2067);await move(page,'w',1567);await move(page,'a',800);await move(page,'e',40);
 await expect(page.getByTestId('objective')).toHaveText('Bring both cats to the green door.');
 await move(page,'d',1800);await move(page,'w',300);await move(page,'e',40);
 await expect(page.getByRole('heading',{name:'Better together.'})).not.toBeVisible();
 await move(page,'ArrowRight',733);await move(page,'ArrowUp',1867);await move(page,'/',40);
 await expect(page.getByRole('heading',{name:'Better together.'})).toBeVisible();
 await expect(page.getByTestId('objective')).toHaveText('A little teamwork. A big adventure.');
 await page.screenshot({path:'.artifacts/co-op/completed-room.png',fullPage:true});
 await page.getByRole('button',{name:'Play again'}).click();
 await expect(page.getByTestId('objective')).toHaveText('Stand on both paw switches together.');
 expect(errors).toEqual([]);
});
test('cats boop and groom only while idle nearby; movement interrupts',async({page})=>{
 await page.clock.runFor(5400);await expect(page.getByTestId('cat-0')).toHaveAttribute('aria-label',/booping/);
 await expect(page.getByText('A little nose boop. ♡')).toBeVisible();
 await page.screenshot({path:'.artifacts/co-op/idle-boop.png',fullPage:true});
 await page.clock.runFor(4000);await expect(page.getByTestId('cat-1')).toHaveAttribute('aria-label',/grooming/);
 await move(page,'a',1100);await expect(page.getByTestId('cat-0')).not.toHaveAttribute('aria-label',/grooming|booping/);
 await page.clock.runFor(6000);await expect(page.getByTestId('cat-0')).not.toHaveAttribute('aria-label',/grooming|booping/);
});
test('furniture blocks movement and pause freezes position and idle timer',async({page})=>{
 await move(page,'w',1200);const y=Number(await page.getByTestId('cat-0').getAttribute('data-y'));expect(y).toBeGreaterThanOrEqual(346);expect(y).toBeLessThan(350);
 await page.getByRole('button',{name:'Pause game'}).click();const before=await page.getByTestId('cat-0').getAttribute('data-x');await move(page,'a',1200);expect(await page.getByTestId('cat-0').getAttribute('data-x')).toBe(before);
 await page.getByRole('button',{name:'Keep exploring'}).click();await move(page,'a',400);expect(Number(await page.getByTestId('cat-0').getAttribute('data-x'))).toBeLessThan(Number(before));
 await page.getByRole('button',{name:'Restart room'}).click();await expect(page.getByTestId('cat-0')).toHaveAttribute('data-x','300.0');
});
test('mobile layout, touch controls, help and local photo previews',async({page})=>{
 await page.setViewportSize({width:390,height:844});
 expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBe(true);
 await page.screenshot({path:'.artifacts/co-op/mobile-room.png',fullPage:true});
 const right=page.getByRole('button',{name:'Move →',exact:true}).first();await right.scrollIntoViewIfNeeded();const box=(await right.boundingBox())!;await page.mouse.move(box.x+box.width/2,box.y+box.height/2);await page.mouse.down();await page.clock.runFor(400);await page.mouse.up();expect(Number(await page.getByTestId('cat-0').getAttribute('data-x'))).toBeGreaterThan(340);
 await page.getByRole('button',{name:'How to play'}).click();await expect(page.getByRole('dialog')).toContainText('five seconds');await page.getByRole('button',{name:'Let’s explore'}).click();
 await page.getByRole('button',{name:'Your house'}).click();await expect(page.getByRole('dialog')).toContainText('not uploaded or automatically converted');
 await page.locator('input[type=file]').setInputFiles({name:'sample-house.svg',mimeType:'image/svg+xml',buffer:Buffer.from('<svg xmlns="http://www.w3.org/2000/svg" width="80" height="80"><rect width="80" height="80" fill="green"/></svg>')});
 await expect(page.getByRole('img',{name:'sample-house.svg'})).toBeVisible();await page.getByRole('button',{name:'Remove sample-house.svg'}).click();await expect(page.getByRole('img',{name:'sample-house.svg'})).not.toBeVisible();
 await page.getByRole('button',{name:'Close dialog'}).click();
});
test('desktop opening room',async({page})=>{await page.screenshot({path:'.artifacts/co-op/desktop-room.png',fullPage:true});expect(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth)).toBe(true)});
