export type Cat = { x: number; y: number; moving: boolean; facing: number };
export type State = { cats: [Cat, Cat]; stage: number; idle: number; interaction: string; elapsed: number; paused: boolean; notice: string };
export const pads = [{ x: 165, y: 350 }, { x: 515, y: 350 }];
export const key = { x: 355, y: 115 };
export const door = { x: 625, y: 70 };
export const obstacles = [ { x: 60, y: 70, w: 165, h: 120 }, { x: 295, y: 230, w: 125, h: 100 }, { x: 70, y: 470, w: 120, h: 65 }, { x: 480, y: 470, w: 140, h: 65 } ];
export const distance = (a: {x:number;y:number}, b: {x:number;y:number}) => Math.hypot(a.x-b.x,a.y-b.y);
export const initialState = (): State => ({ cats: [{ x: 300, y: 405, moving: false, facing: 1 }, { x: 370, y: 425, moving: false, facing: -1 }], stage: 0, idle: 0, interaction: '', elapsed: 0, paused: false, notice: '' });
export function advance(s: State, keys: Set<string>, dt: number): State {
  if (s.paused || s.stage === 3) return s;
  const cats = s.cats.map((cat, i) => {
    const controls = i === 0 ? ['a','d','w','s'] : ['arrowleft','arrowright','arrowup','arrowdown'];
    let dx = Number(keys.has(controls[1]))-Number(keys.has(controls[0]));
    let dy = Number(keys.has(controls[3]))-Number(keys.has(controls[2]));
    const length = Math.hypot(dx,dy); if(length){dx/=length;dy/=length;}
    const valid = (x:number,y:number) => x>=25 && x<=675 && y>=30 && y<=570 && !obstacles.some(o=>x>o.x-16 && x<o.x+o.w+16 && y>o.y-16 && y<o.y+o.h+16);
    let {x,y}=cat;
    if(valid(x+dx*150*dt,y)) x+=dx*150*dt;
    if(valid(x,y+dy*150*dt)) y+=dy*150*dt;
    return {x,y,moving:!!length,facing:dx ? Math.sign(dx) : cat.facing};
  }) as [Cat,Cat];
  let stage=s.stage, notice=s.notice;
  if(stage===0 && pads.every(p=>cats.some(c=>distance(c,p)<32))) {stage=1;notice='Two paws are better than one! The key is free.';}
  if(stage===1 && cats.some((c,i)=>distance(c,key)<55 && keys.has(i===0?'e':'/'))) {stage=2;notice='A perfect little heist. Meet at the green door.';}
  if(stage===2 && cats.every(c=>distance(c,door)<73) && (keys.has('e')||keys.has('/'))) {stage=3;notice='Home is better together.';}
  const idle=cats.some(c=>c.moving)?0:s.idle+dt;
  const close=distance(cats[0],cats[1])<115;
  const interaction=idle>=5 && close ? (Math.floor((idle-5)/4)%2===0?'booping':'grooming') : '';
  return {...s,cats,stage,notice,idle,interaction,elapsed:s.elapsed+dt};
}
