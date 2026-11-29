import * as THREE from 'https://cdn.jsdelivr.net/npm/three@0.160.0/build/three.module.js';
import { loadRealMap } from './osm.js';
import { openRealMap, setRealMapPlace, updateRealMapPlayer } from './realmap.js';

const scene = new THREE.Scene();
scene.background = new THREE.Color(0x9bb6c5);
scene.fog = new THREE.Fog(0x9bb6c5, 65, 240);
const camera = new THREE.PerspectiveCamera(65, innerWidth/innerHeight, .1, 700);
const renderer = new THREE.WebGLRenderer({antialias:true});
renderer.setSize(innerWidth,innerHeight); renderer.setPixelRatio(Math.min(devicePixelRatio,2));
renderer.shadowMap.enabled=true; renderer.shadowMap.type=THREE.PCFSoftShadowMap;
renderer.toneMapping=THREE.ACESFilmicToneMapping; renderer.toneMappingExposure=1.05;
document.body.appendChild(renderer.domElement);

scene.add(new THREE.HemisphereLight(0xddeeff,0x59604c,2.0));
const sun=new THREE.DirectionalLight(0xffe2b4,2.2); sun.position.set(-45,80,35); sun.castShadow=true; sun.shadow.mapSize.set(2048,2048); scene.add(sun);

const mat=(color,roughness=0.9)=>new THREE.MeshStandardMaterial({color,roughness});
const mats={ground:mat(0x71806a),road:mat(0x343b40),line:mat(0xe4d9a7),side:mat(0x9b9b8b),building:[mat(0xc5b49a),mat(0xd3c6ac),mat(0xb9b3a5),mat(0x9eaaad)],glass:mat(0x344e5b,.35),car:mat(0x9b2925,.35),wheel:mat(0x17191b),skin:mat(0xc28b65),shirt:mat(0x263b4a),pants:mat(0x22272c)};
let world=new THREE.Group(); scene.add(world);
let player,car,activeVehicle=false,place='dushanbe',clockTime=12,toastTimer;
const keys={}; let yaw=0, pitch=.25, speed=0, steering=0;
document.getElementById('real-map-open')?.addEventListener('click',()=>openRealMap(place));
const playerRoot=new THREE.Group();
function box(parent,w,h,d,x,y,z,material){const m=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),material);m.position.set(x,y,z);m.castShadow=true;m.receiveShadow=true;parent.add(m);return m;}
function buildRoad(parent,x,z,w,d){box(parent,w,.12,d,x,.06,z,mats.road); if(w>d){for(let xx=x-w/2+3;xx<x+w/2-2;xx+=7)box(parent,.8,.025,.12,xx,.13,z,mats.line)}else{for(let zz=z-d/2+3;zz<z+d/2-2;zz+=7)box(parent,.12,.025,.8,x,.13,zz,mats.line)}}
function createSomoniMonument(){
 const g=new THREE.Group();g.name='somoni-monument';
 const stone=new THREE.MeshStandardMaterial({color:0xc9b99a,roughness:.78});
 const gold=new THREE.MeshStandardMaterial({color:0xd8a62e,metalness:.72,roughness:.28});
 const bronze=new THREE.MeshStandardMaterial({color:0x80603b,metalness:.62,roughness:.42});
 const dark=new THREE.MeshStandardMaterial({color:0x756b5b,roughness:.9});
 const addBox=(w,h,d,x,y,z,m)=>{const o=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),m);o.position.set(x,y,z);o.castShadow=true;o.receiveShadow=true;g.add(o);return o};
 const addCylinder=(rt,rb,h,x,y,z,m,segments=20)=>{const o=new THREE.Mesh(new THREE.CylinderGeometry(rt,rb,h,segments),m);o.position.set(x,y,z);o.castShadow=true;g.add(o);return o};
 // Memorial platform and stair-like plinth
 addBox(29,.7,23,0,.35,0,dark);
 addBox(22,.65,17,0,1.02,0,stone);
 addBox(15,.8,11,0,1.72,0,gold);
 // Monument arch: two monumental piers and a high curved crown
 addBox(3.2,29,3.2,-9,16.2,0,stone);
 addBox(3.2,29,3.2,9,16.2,0,stone);
 addBox(22,2.1,3.5,0,30.8,0,gold);
 const arch=new THREE.Mesh(new THREE.TorusGeometry(8.6,1.05,12,48,Math.PI),gold);
 arch.position.set(0,30.8,-.2);arch.castShadow=true;g.add(arch);
 addCylinder(2.1,2.7,1.1,0,33.1,0,gold,32);
 const dome=new THREE.Mesh(new THREE.SphereGeometry(2.1,24,16,0,Math.PI*2,0,Math.PI/2),gold);dome.position.set(0,33.5,0);dome.castShadow=true;g.add(dome);
 // Stylized bronze figure on a tall central pedestal
 addBox(4.8,3.2,4.8,0,3.7,0,dark);
 addCylinder(1.55,1.9,1.1,0,5.85,0,stone,24);
 addCylinder(.72,1.05,4.1,0,8.35,0,bronze,18);
 const head=new THREE.Mesh(new THREE.SphereGeometry(.72,18,14),bronze);head.position.set(0,10.9,0);head.castShadow=true;g.add(head);
 addBox(.38,3.2,.38,.95,8.65,0,bronze);
 addBox(.32,3.6,.32,1.45,9.35,0,bronze);
 // Seven-star motif on the scepter and arch face
 for(let i=0;i<7;i++){const star=new THREE.Mesh(new THREE.OctahedronGeometry(.34),gold);star.position.set((i-3)*1.05,27.4,1.85);g.add(star)}
 return g;
}
function makeCar(parent,x,z){const g=new THREE.Group();g.position.set(x,0,z);parent.add(g);box(g,2.1,.65,4.2,0,.75,0,mats.car);box(g,1.65,.7,2.1,0,1.35,-.15,mats.glass);for(const wx of [-1.08,1.08])for(const wz of [-1.35,1.35]){const wheel=new THREE.Mesh(new THREE.CylinderGeometry(.38,.38,.22,18),mats.wheel);wheel.rotation.z=Math.PI/2;wheel.position.set(wx,.38,wz);wheel.castShadow=true;g.add(wheel)}return g}
function makePlayer(parent,x,z){const g=new THREE.Group();g.position.set(x,0,z);parent.add(g);box(g,.55,.8,.35,0,1.05,0,mats.shirt);const head=new THREE.Mesh(new THREE.SphereGeometry(.22,16,12),mats.skin);head.position.y=1.62;head.castShadow=true;g.add(head);box(g,.22,.65,.25,-.16,.35,0,mats.pants);box(g,.22,.65,.25,.16,.35,0,mats.pants);return g}
function clearWorld(){scene.remove(world);world=new THREE.Group();scene.add(world)}
function addBuilding(x,z,w,d,h,index){const b=new THREE.Group();b.position.set(x,0,z);world.add(b);const material=mats.building[index%mats.building.length];box(b,w,h,d,0,h/2,0,material);box(b,w+.12,.18,d+.12,0,h+.08,0,mat(0x77746a));for(let y=1.2;y<h-0.3;y+=1.5){for(let xx=-w/2+.6;xx<w/2-.3;xx+=1.5){const win=box(b,.55,.65,.035,xx,y,d/2+.025,mats.glass);win.castShadow=false}}}
function addTree(x,z){const trunk=box(world,.3,1.8,.3,x,.9,z,mat(0x6d4a2d));const crown=new THREE.Mesh(new THREE.SphereGeometry(1.1,10,8),mat(0x3e6742));crown.position.set(x,2.5,z);crown.castShadow=true;world.add(crown)}
function makeWorld(which){
 clearWorld();
 const isHighway=which==='highway', isDanghara=which==='danghara';
 scene.background=new THREE.Color(isHighway?0x9ab3c0:0xa7bdc8);scene.fog.color.copy(scene.background);
 const ground=new THREE.Mesh(new THREE.PlaneGeometry(9000,9000),mats.ground);ground.name='base-ground';ground.rotation.x=-Math.PI/2;ground.receiveShadow=true;world.add(ground);
 if(isHighway){
   // Prototype corridor: road and low-poly mountain ridges; geographic alignment is a placeholder pending OSM/DEM import.
   buildRoad(world,0,0,11,300);
   for(let i=0;i<18;i++){const m=new THREE.Mesh(new THREE.ConeGeometry(18+Math.random()*10,35+Math.random()*35,5),mat(i%2?0x687b68:0x7c8d79));m.position.set((i%2?1:-1)*(22+Math.random()*25),15,-130+i*16);m.rotation.z=(Math.random()-.5)*.2;world.add(m)}
   for(let z=-120;z<130;z+=28){box(world,1.2,.7,1.2,8,.35,z,mat(0xb5a17e))}
 } else {
   buildRoad(world,0,0,13,190);buildRoad(world,0,-25,180,11);buildRoad(world,-48,35,9,100);buildRoad(world,48,35,9,100);
   for(let z=-75;z<=75;z+=25){for(let x of [-75,-52,52,75]){addBuilding(x,z,13+Math.random()*5,12+Math.random()*5,5+Math.random()*9,Math.floor(Math.random()*4))}}
   for(let x=-35;x<=35;x+=17){for(let z of [-70,70])addBuilding(x,z,10,11,4+Math.random()*5,Math.floor(Math.random()*4))}
   for(let i=0;i<18;i++)addTree((Math.random()-.5)*150,(Math.random()-.5)*150);
   // Landmark-style central square, intentionally generic until surveyed building models are added.
   const plaza=box(world,22,.15,18,0,.08,-8,mat(0xb6aa91));box(world,2,5,2,0,2.5,-8,mat(0x9d8c69));
 }
 world.add(createSomoniMonument());
 car=makeCar(world,-2,28);player=makePlayer(world,-5,25);activeVehicle=false;speed=0;
 setRealMapPlace(which);
 const targetWorld=world;
 const status=document.getElementById('map-status');status.className='map-status';status.textContent='КАРТА: ЗАГРУЗКА OSM…';
 const realLayer=new THREE.Group();realLayer.name='osm-real-map';
 loadRealMap(realLayer,which,mats).then(stats=>{
   if(world!==targetWorld)return;
   if(stats.roads===0&&stats.buildings===0)throw new Error('В выбранной области нет объектов OSM');
   for(const child of [...world.children])if(child!==car&&child!==player&&child.name!=='base-ground'&&child.name!=='somoni-monument')world.remove(child);
   world.add(realLayer);status.className='map-status real';status.textContent='OSM · '+stats.roads+' ДОРОГ · '+stats.buildings+' ЗДАНИЙ · '+stats.pois+' ОРИЕНТИРОВ';
   showToast('Карта загружена: '+stats.roads+' дорог, '+stats.buildings+' зданий, '+stats.pois+' ориентиров');
 }).catch(error=>{if(world===targetWorld){status.className='map-status error';status.textContent='КАРТА: ДЕМО · OSM НЕДОСТУПЕН';showToast('Не удалось загрузить OSM. Используется демонстрационная карта.')}});
 camera.position.set(0,5,27);yaw=0;pitch=.18;
 document.getElementById('location').textContent='ПЛОЩАДЬ ДУСТӢ · ИСМОИЛИ СОМOНИ';
 document.getElementById('coords').textContent='38.57393° N · 68.78536° E';
 document.querySelectorAll('.location-switch button').forEach(b=>b.classList.toggle('active',b.dataset.place===which));
 showToast('Площадь Дустӣ · монумент Исмоили Сомони');
}
function showToast(t){const el=document.getElementById('toast');el.textContent=t;el.style.opacity=1;clearTimeout(toastTimer);toastTimer=setTimeout(()=>el.style.opacity=0,2300)}
const updateButton=document.getElementById('update-btn');
if(updateButton){
 updateButton.addEventListener('click',async()=>{
  updateButton.disabled=true;
  const oldLabel=updateButton.textContent;
  updateButton.textContent='ПРОВЕРКА…';
  try{
   const response=await fetch('https://api.github.com/repos/ERRORoX/Dushanbe-GTA/commits/main',{headers:{'Accept':'application/vnd.github+json'}});
   if(!response.ok)throw new Error('GitHub API: '+response.status);
   const latest=await response.json();
   const latestSha=latest.sha;
   const knownSha=localStorage.getItem('dushanbeGtaLatestCommit');
   if(knownSha===latestSha){
    showToast('У вас уже последняя версия · '+latestSha.slice(0,7));
    updateButton.textContent='АКТУАЛЬНО';
    setTimeout(()=>{updateButton.textContent=oldLabel},2500);
   }else{
    localStorage.setItem('dushanbeGtaLatestCommit',latestSha);
    showToast('Найдена версия '+latestSha.slice(0,7)+' · скачиваем ZIP');
    updateButton.textContent='СКАЧИВАНИЕ…';
    const link=document.createElement('a');
    link.href='https://github.com/ERRORoX/Dushanbe-GTA/archive/refs/heads/main.zip';
    link.download='Dushanbe-GTA-main.zip';
    document.body.appendChild(link);link.click();link.remove();
    setTimeout(()=>{showToast('ZIP скачан. Распакуйте его поверх папки игры после остановки сервера.');updateButton.textContent=oldLabel},3500);
   }
  }catch(error){
   console.error('Update check failed:',error);
   showToast('Не удалось проверить GitHub. Проверьте интернет и повторите.');
   updateButton.textContent=oldLabel;
  }finally{updateButton.disabled=false}
 });
}
function enterExit(){if(!activeVehicle&&player.position.distanceTo(car.position)<5){activeVehicle=true;showToast('Вы сели в автомобиль')}else if(activeVehicle){activeVehicle=false;player.position.set(car.position.x+3,0,car.position.z);showToast('Вы вышли из автомобиля')}else showToast('Подойдите ближе к автомобилю')}
window.addEventListener('keydown',e=>{keys[e.code]=true;if(e.code==='KeyE')enterExit()});window.addEventListener('keyup',e=>keys[e.code]=false);
let dragging=false,lastX=0,lastY=0;renderer.domElement.addEventListener('pointerdown',e=>{dragging=true;lastX=e.clientX;lastY=e.clientY;renderer.domElement.setPointerCapture(e.pointerId)});renderer.domElement.addEventListener('pointerup',()=>dragging=false);renderer.domElement.addEventListener('pointermove',e=>{if(!dragging)return;yaw-=(e.clientX-lastX)*.005;pitch=Math.max(-.05,Math.min(.8,pitch+(e.clientY-lastY)*.003));lastX=e.clientX;lastY=e.clientY});
// Игровая сборка пока ограничена центральным районом Душанбе.
const touchMap={up:'KeyW',down:'KeyS',left:'KeyA',right:'KeyD'};for(const [id,code] of Object.entries(touchMap)){const el=document.getElementById(id);el.addEventListener('touchstart',e=>{e.preventDefault();keys[code]=true},{passive:false});el.addEventListener('touchend',()=>keys[code]=false)}document.getElementById('mobile-enter').addEventListener('click',enterExit);
function update(dt){
 const forward=(keys.KeyW||keys.ArrowUp?1:0)-(keys.KeyS||keys.ArrowDown?1:0), turn=(keys.KeyD||keys.ArrowRight?1:0)-(keys.KeyA||keys.ArrowLeft?1:0);
 if(activeVehicle){speed+=(forward*20*dt);speed*=Math.pow(.985,dt*60);speed=Math.max(-8,Math.min(38,speed));steering=turn;car.rotation.y-=turn*dt*(.9+Math.abs(speed)*.025)*Math.sign(speed||1);car.position.x+=Math.sin(car.rotation.y)*speed*dt;car.position.z+=Math.cos(car.rotation.y)*speed*dt;player.position.copy(car.position)}
 else{const dir=new THREE.Vector3(Math.sin(yaw),0,Math.cos(yaw));const side=new THREE.Vector3(Math.cos(yaw),0,-Math.sin(yaw));const move=dir.multiplyScalar(forward).add(side.multiplyScalar(turn));if(move.lengthSq()>0){move.normalize().multiplyScalar((keys.ShiftLeft?10:5)*dt);player.position.add(move);player.rotation.y=Math.atan2(move.x,move.z)}}
 const target=activeVehicle?car.position:player.position;const distance=activeVehicle?12:8;const desired=new THREE.Vector3(target.x-Math.sin(yaw)*distance, target.y+4+pitch*5, target.z-Math.cos(yaw)*distance);camera.position.lerp(desired,1-Math.pow(.001,dt));camera.lookAt(target.x,target.y+1.1,target.z);
 document.getElementById('speed').textContent=String(Math.round(Math.abs(speed)*3.6)).padStart(2,'0');document.getElementById('vehicle-state').textContent=activeVehicle?'В АВТОМОБИЛЕ':'ПЕШЕХОД';
 updateRealMapPlayer(target.x,target.z,place);
}
let last=performance.now();function animate(now){requestAnimationFrame(animate);const dt=Math.min((now-last)/1000,.04);last=now;update(dt);renderer.render(scene,camera)}makeWorld('dushanbe');animate(last);
setInterval(()=>{clockTime=(clockTime+1)%24;document.getElementById('clock').textContent=String(clockTime).padStart(2,'0')+':00'},30000);
window.addEventListener('resize',()=>{camera.aspect=innerWidth/innerHeight;camera.updateProjectionMatrix();renderer.setSize(innerWidth,innerHeight)});
setTimeout(()=>{const l=document.getElementById('loading');l.style.opacity=0;setTimeout(()=>l.remove(),550)},900);