/* Silent Dusk — original fictional Vietnamese town. All coordinates in tiles. */
(()=>{
'use strict';
const T=16,W=72,H=54;
const buildings=[
{id:'home',name:'NHÀ BÁC TƯ',short:'Nhà bác Tư',x:18,y:16,w:11,h:8,roof:'rust',color:'#a99b79',kind:'house'},
{id:'shop',name:'TẠP HÓA CÔ HẠNH',short:'Tạp hóa',x:40,y:16,w:12,h:8,roof:'blue',color:'#8ca498',kind:'shop'},
{id:'clinic',name:'TRẠM Y TẾ AN BÌNH',short:'Trạm y tế',x:10,y:31,w:14,h:9,roof:'green',color:'#c4c2a1',kind:'clinic'},
{id:'school',name:'TRƯỜNG TIỂU HỌC',short:'Trường học',x:40,y:31,w:17,h:10,roof:'rust',color:'#b9b29a',kind:'school'},
{id:'radio',name:'ĐÀI TRUYỀN THANH',short:'Đài truyền thanh',x:17,y:5,w:12,h:9,roof:'grey',color:'#9daaa7',kind:'radio'},
{id:'bus',name:'BẾN XE AN BÌNH',short:'Bến xe',x:48,y:5,w:14,h:9,roof:'blue',color:'#b0b6a4',kind:'bus'},
{id:'temple',name:'ĐÌNH AN BÌNH',short:'Đình làng',x:5,y:15,w:11,h:9,roof:'temple',color:'#b4a58b',kind:'temple'},
{id:'cafe',name:'CÀ PHÊ VÕNG',short:'Cà phê',x:56,y:16,w:10,h:8,roof:'rust',color:'#ae987d',kind:'cafe'}
];
for(let b of buildings){b.door={x:(b.x+b.w/2)*T,y:(b.y+b.h)*T+9};}
const types=Array.from({length:H},()=>Array(W).fill('grass'));
function paint(x,y,w,h,t){for(let j=Math.max(0,y);j<Math.min(H,y+h);j++)for(let i=Math.max(0,x);i<Math.min(W,x+w);i++)types[j][i]=t}
paint(0,0,W,2,'border');paint(0,H-2,W,2,'border');paint(0,0,2,H,'border');paint(W-2,0,2,H,'border');
paint(29,2,9,H-4,'road');paint(2,24,W-4,6,'road');paint(4,14,64,2,'alley');paint(4,40,36,2,'alley');paint(38,41,30,3,'alley');
paint(2,44,25,8,'rice');paint(45,45,25,7,'rice');paint(2,4,11,9,'rice');paint(64,4,6,10,'rice');
paint(2,31,5,10,'water');paint(62,31,8,12,'water');
for(let b of buildings){paint(b.x-1,b.y-1,b.w+2,b.h+2,'yard');paint(b.x,b.y,b.w,b.h,'wall');}
paint(29,2,9,H-4,'road');paint(2,24,W-4,6,'road');for(let b of buildings)paint(Math.floor(b.x+b.w/2)-1,b.y+b.h,3,1,'yard');
const props=[
{type:'lamp',x:28,y:22},{type:'lamp',x:38.4,y:22},{type:'lamp',x:28,y:33},{type:'lamp',x:38.4,y:39},{type:'lamp',x:28,y:10},{type:'lamp',x:38.4,y:7},
{type:'bike',x:27,y:23,rot:0},{type:'bike',x:42,y:23},{type:'bike',x:54,y:25},{type:'bike',x:24,y:40},{type:'bike',x:45,y:40},{type:'bike',x:20,y:15},
{type:'stools',x:57,y:23},{type:'stools',x:62,y:23},{type:'flag',x:41,y:41},{type:'flag',x:24,y:14},{type:'cart',x:54,y:26},{type:'barrier',x:32,y:2.2},
{type:'well',x:7,y:26},{type:'altar',x:12,y:22.8},{type:'bin',x:24,y:24},{type:'bin',x:51,y:24},{type:'tank',x:15,y:31},{type:'tank',x:59,y:16},
{type:'bus',x:56,y:14.6}
];
const trees=[];let seed=1988;function rand(){seed=(seed*1664525+1013904223)>>>0;return seed/4294967296}
for(let i=0;i<160;i++){let x=3+Math.floor(rand()*(W-6)),y=3+Math.floor(rand()*(H-6));if(types[y][x]==='grass'&&!trees.some(t=>Math.hypot(t.x-x,t.y-y)<2)){trees.push({x:x+.4,y:y+.6,type:rand()<.35?'banana':'tree',v:Math.floor(rand()*3)});}}
const ROOM_W=18,ROOM_H=13;
const rooms={
home:{name:'NHÀ BÁC TƯ',safe:true,items:[{id:'home_water',item:'water',x:3,y:4},{id:'home_bat',item:'battery',x:13,y:4},{id:'home_food',item:'food',x:4,y:8}],furniture:[{type:'bed',x:2,y:2,w:3,h:3},{type:'table',x:3,y:5,w:3,h:2},{type:'cabinet',x:12,y:2,w:4,h:2},{type:'altar',x:7,y:2,w:3,h:2},{type:'chair',x:12,y:8,w:2,h:2}],interact:[{id:'rest',x:5,y:3,label:'Nghỉ ngơi / lưu game'},{id:'home_note',x:8,y:4,label:'Mẩu giấy của bác Tư'}]},
shop:{name:'TẠP HÓA CÔ HẠNH',items:[{id:'fuse',item:'fuse',x:14,y:3},{id:'shop_water',item:'water',x:4,y:5},{id:'shop_food',item:'food',x:13,y:8},{id:'shop_bat',item:'battery',x:9,y:3}],furniture:[{type:'shelf',x:2,y:2,w:3,h:3},{type:'shelf',x:2,y:7,w:3,h:3},{type:'shelf',x:7,y:2,w:5,h:2},{type:'shelf',x:12,y:7,w:4,h:2},{type:'counter',x:14,y:4,w:3,h:2}],interact:[{id:'shop_note',x:8,y:5,label:'Sổ bán hàng'}]},
clinic:{name:'TRẠM Y TẾ AN BÌNH',items:[{id:'med',item:'medkit',x:13,y:4},{id:'clinic_water',item:'water',x:3,y:8}],furniture:[{type:'bed',x:2,y:2,w:3,h:3},{type:'bed',x:2,y:6,w:3,h:3},{type:'cabinet',x:12,y:2,w:4,h:2},{type:'table',x:12,y:7,w:4,h:2}],interact:[{id:'clinic_note',x:8,y:3,label:'Đọc hồ sơ khẩn cấp'},{id:'survivor',x:7,y:7,label:'Nói chuyện với cô Hạnh'}]},
school:{name:'TRƯỜNG TIỂU HỌC AN BÌNH',items:[{id:'antenna',item:'antenna',x:13,y:3},{id:'school_bat',item:'battery',x:4,y:9}],furniture:[{type:'board',x:4,y:1,w:10,h:1},{type:'desk',x:3,y:3,w:3,h:2},{type:'desk',x:3,y:6,w:3,h:2},{type:'desk',x:11,y:5,w:3,h:2},{type:'desk',x:11,y:8,w:3,h:2}],interact:[{id:'school_note',x:8,y:3,label:'Đọc bảng đen'}]},
radio:{name:'ĐÀI TRUYỀN THANH',items:[{id:'radio_bat',item:'battery',x:3,y:8}],furniture:[{type:'equipment',x:2,y:2,w:5,h:2},{type:'equipment',x:11,y:2,w:5,h:2},{type:'table',x:12,y:7,w:4,h:2}],interact:[{id:'transmitter',x:8,y:4,label:'Bộ phát sóng khẩn cấp'},{id:'radio_note',x:5,y:5,label:'Nhật ký kỹ thuật viên'}]},
bus:{name:'BẾN XE AN BÌNH',items:[{id:'bus_food',item:'food',x:4,y:4}],furniture:[{type:'bench',x:2,y:3,w:5,h:1},{type:'bench',x:11,y:3,w:5,h:1},{type:'counter',x:11,y:7,w:5,h:2}],interact:[{id:'bus_note',x:8,y:3,label:'Xem bảng chuyến xe'}]},
temple:{name:'ĐÌNH AN BÌNH',items:[{id:'temple_food',item:'food',x:4,y:8}],furniture:[{type:'altar',x:5,y:2,w:8,h:2},{type:'bench',x:2,y:5,w:2,h:4},{type:'bench',x:14,y:5,w:2,h:4}],interact:[{id:'temple_note',x:8,y:5,label:'Đọc lời nhắn trên cửa'}]},
cafe:{name:'CÀ PHÊ VÕNG',items:[{id:'cafe_water',item:'water',x:4,y:3},{id:'cafe_food',item:'food',x:10,y:8}],furniture:[{type:'table',x:3,y:5,w:3,h:2},{type:'table',x:11,y:5,w:3,h:2},{type:'counter',x:12,y:2,w:4,h:2}],interact:[{id:'cafe_note',x:8,y:3,label:'Đọc tờ báo cũ'}]}
};
const exit={x:33.5*T,y:2.5*T},spawn={x:26*T,y:26.5*T};
function solid(scene,x,y){let tx=Math.floor(x/T),ty=Math.floor(y/T);if(scene==='town'){return tx<0||ty<0||tx>=W||ty>=H||['wall','border','water','rice'].includes(types[ty][tx]);}
let r=rooms[scene];if(!r)return true;if(tx<1||ty<1||tx>=ROOM_W-1||ty>=ROOM_H-1)return true;return r.furniture.some(f=>tx>=f.x&&tx<f.x+f.w&&ty>=f.y&&ty<f.y+f.h);}
function canWalk(scene,x,y,r=4){return [[r,0],[-r,0],[0,r],[0,-r],[0,0]].every(([a,b])=>!solid(scene,x+a,y+b))}
function move(scene,p,dx,dy,r=4){if(canWalk(scene,p.x+dx,p.y,r))p.x+=dx;if(canWalk(scene,p.x,p.y+dy,r))p.y+=dy;}
function path(start,end){let sx=Math.floor(start.x/T),sy=Math.floor(start.y/T),ex=Math.floor(end.x/T),ey=Math.floor(end.y/T);let k=(x,y)=>y*W+x,goal=k(ex,ey),first=k(sx,sy),q=[first],prev=new Map([[first,-1]]);for(let i=0;i<q.length&&i<4500;i++){let n=q[i],x=n%W,y=Math.floor(n/W);if(n===goal){let a=[];while(n!==first){a.push({x:(n%W+.5)*T,y:(Math.floor(n/W)+.5)*T});n=prev.get(n)}return a.reverse();}for(let [dx,dy]of [[1,0],[-1,0],[0,1],[0,-1]]){let nx=x+dx,ny=y+dy,nn=k(nx,ny);if(!prev.has(nn)&&canWalk('town',(nx+.5)*T,(ny+.5)*T,4)){prev.set(nn,n);q.push(nn)}}}return [];}
const ITEMS={water:{name:'Nước uống',icon:'◉',desc:'Phục hồi 40% khát',consumable:true},food:{name:'Bánh mì',icon:'▰',desc:'Phục hồi 40% đói',consumable:true},battery:{name:'Pin AA',icon:'▮',desc:'Phục hồi 75% pin đèn',consumable:true},medkit:{name:'Hộp sơ cứu',icon:'✚',desc:'Phục hồi 45 máu',consumable:true},fuse:{name:'Cầu chì',icon:'ϟ',desc:'Linh kiện bộ phát',quest:true},antenna:{name:'Ăng-ten thay thế',icon:'⌁',desc:'Linh kiện bộ phát',quest:true}};
function newState(){return {version:1,scene:'town',p:{...spawn,angle:0},minute:1100,health:100,stamina:100,battery:94,sanity:100,hunger:100,thirst:100,inventory:{water:1,food:1,battery:1},taken:[],notes:[],rescued:false,repaired:false,signal:false,flash:true,radio:false,freq:91.5,events:['18:20 — Tỉnh dậy trong thị trấn mất điện.'],elapsed:0,ended:false,waypoint:null}}
function countItems(s){return Object.values(s.inventory).reduce((a,b)=>a+b,0)}
function addItem(s,id){if(!ITEMS[id]||(!ITEMS[id].quest&&countItems(s)>=10))return false;s.inventory[id]=(s.inventory[id]||0)+1;return true}
function useItem(s,id){if(!s.inventory[id]||!ITEMS[id]?.consumable)return false;let [prop,val]=({food:['hunger',40],water:['thirst',40],battery:['battery',75],medkit:['health',45]})[id];if(s[prop]>=100)return false;s[prop]=Math.min(100,s[prop]+val);if(!--s.inventory[id])delete s.inventory[id];return true}
function canRepair(s){return !!(s.inventory.fuse&&s.inventory.antenna&&s.notes.includes('clinic_note'))}
function repair(s){if(s.repaired||!canRepair(s))return false;for(let k of ['fuse','antenna']){if(!--s.inventory[k])delete s.inventory[k]}s.repaired=true;return true}
function lockSignal(s){if(!s.repaired||Math.abs(s.freq-97.3)>.051)return false;s.signal=true;return true}
function validSave(s){return !!(s&&s.version===1&&(s.scene==='town'||rooms[s.scene])&&s.p&&Number.isFinite(s.p.x)&&Number.isFinite(s.p.y)&&canWalk(s.scene,s.p.x,s.p.y,2)&&Number.isFinite(s.health)&&s.health>0&&s.inventory&&Array.isArray(s.taken)&&Array.isArray(s.notes)&&!s.ended)}
const api={T,W,H,buildings,types,props,trees,ROOM_W,ROOM_H,rooms,exit,spawn,solid,canWalk,move,path,ITEMS,newState,countItems,addItem,useItem,canRepair,repair,lockSignal,validSave};if(typeof module!=='undefined')module.exports=api;else window.SDWorld=api;
})();
