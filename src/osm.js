import * as THREE from 'https://cdn.jsdelivr.net/npm/three@0.160.0/build/three.module.js';

const AREAS = {
  dushanbe: { name:'Площадь Дустӣ · монумент Исмоили Сомони', center:[38.57393,68.78536], bbox:[38.5665,68.7760,38.5815,68.7955] },
  danghara: { name:'Дангара', center:[38.0958,69.3400], bbox:[38.075,69.315,38.118,69.370] },
  highway: { name:'Трасса Душанбе — Дангара', center:[38.30,69.06], bbox:[38.275,69.025,38.325,69.095] }
};
const ENDPOINTS = [
  'https://overpass-api.de/api/interpreter',
  'https://overpass.kumi.systems/api/interpreter',
  'https://overpass.nchc.org.tw/api/interpreter'
];

function localPoint(lat,lon,center){
  const [clat,clon]=center;
  const x=(lon-clon)*111320*Math.cos(clat*Math.PI/180);
  const north=(lat-clat)*110540;
  return {x,z:-north,north};
}
function roadWidth(type){
  if(type==='motorway'||type==='trunk')return 8;
  if(type==='primary'||type==='secondary')return 6;
  if(type==='tertiary')return 4.2;
  if(type==='residential'||type==='unclassified')return 3.2;
  return 2.2;
}
function makeRibbon(points,width,material){
  if(points.length<2)return null;
  const positions=[],indices=[];
  for(let i=0;i<points.length;i++){
    const prev=points[Math.max(0,i-1)],next=points[Math.min(points.length-1,i+1)];
    const dx=next.x-prev.x,dz=next.z-prev.z,len=Math.hypot(dx,dz)||1;
    const ox=-(dz/len)*width/2,oz=(dx/len)*width/2;
    positions.push(points[i].x+ox,.11,points[i].z+oz,points[i].x-ox,.11,points[i].z-oz);
    if(i<points.length-1){const a=i*2;indices.push(a,a+1,a+2,a+1,a+3,a+2)}
  }
  const geometry=new THREE.BufferGeometry();
  geometry.setAttribute('position',new THREE.Float32BufferAttribute(positions,3));
  geometry.setIndex(indices);geometry.computeVertexNormals();
  return new THREE.Mesh(geometry,material);
}
function makeBuilding(points,tags,materials){
  if(points.length<4)return null;
  const shape=new THREE.Shape();
  points.forEach((p,i)=>{if(i===0)shape.moveTo(p.x,p.north);else shape.lineTo(p.x,p.north)});
  shape.closePath();
  const parsed=Number.parseFloat(tags.height);
  const levels=Number.parseFloat(tags['building:levels']);
  const height=Number.isFinite(parsed)?Math.max(2.5,Math.min(parsed,55)):Number.isFinite(levels)?Math.max(2.8,Math.min(levels*3.1,48)):5.5;
  const geometry=new THREE.ExtrudeGeometry(shape,{depth:height,bevelEnabled:false,curveSegments:1});
  geometry.rotateX(-Math.PI/2);
  const material=materials.building[Math.abs((height*7|0))%materials.building.length];
  const mesh=new THREE.Mesh(geometry,material);
  mesh.position.y=0;mesh.castShadow=true;mesh.receiveShadow=true;
  return mesh;
}

function poiCategory(tags){
  if(tags.tourism==='museum')return 'МУЗЕЙ';
  if(tags.historic)return 'ИСТОРИЧЕСКОЕ МЕСТО';
  if(tags.amenity==='university')return 'УНИВЕРСИТЕТ';
  if(tags.amenity==='hospital')return 'БОЛЬНИЦА';
  if(tags.amenity==='place_of_worship')return 'РЕЛИГИОЗНЫЙ ОБЪЕКТ';
  if(tags.amenity==='stadium')return 'СТАДИОН';
  if(tags.man_made==='tower')return 'БАШНЯ';
  if(tags.public_transport==='station')return 'СТАНЦИЯ';
  return tags.tourism?'ДОСТОПРИМЕЧАТЕЛЬНОСТЬ':'ОРИЕНТИР';
}
function makePoi(group,point,tags){
  const name=String(tags.name||'').trim();
  if(!name)return false;
  const marker=new THREE.Mesh(new THREE.SphereGeometry(1.05,10,8),new THREE.MeshStandardMaterial({color:0xf0b84e,emissive:0x6b3e08,emissiveIntensity:.45}));
  marker.position.set(point.x,1.35,point.z);marker.castShadow=true;group.add(marker);
  const canvas=document.createElement('canvas');canvas.width=512;canvas.height=112;
  const ctx=canvas.getContext('2d');
  ctx.fillStyle='rgba(5,13,21,.88)';ctx.strokeStyle='#e5b34b';ctx.lineWidth=5;
  ctx.beginPath();ctx.roundRect(5,5,502,102,14);ctx.fill();ctx.stroke();
  ctx.fillStyle='#fff';ctx.font='600 34px Arial,sans-serif';ctx.textAlign='center';ctx.textBaseline='middle';
  let label=name;if(label.length>27)label=label.slice(0,26)+'…';
  ctx.fillText(label,256,43,470);
  ctx.fillStyle='#e5b34b';ctx.font='700 17px Arial,sans-serif';ctx.fillText(poiCategory(tags),256,82,470);
  const texture=new THREE.CanvasTexture(canvas);texture.colorSpace=THREE.SRGBColorSpace;
  const sprite=new THREE.Sprite(new THREE.SpriteMaterial({map:texture,transparent:true,depthWrite:false}));
  sprite.position.set(point.x,5.2,point.z);sprite.scale.set(Math.max(8,Math.min(22,name.length*.48+5)),2.4,1);group.add(sprite);
  return true;
}

async function requestOverpass(bbox){
  const [south,west,north,east]=bbox;
  const query=`[out:json][timeout:35];(way["highway"](${south},${west},${north},${east});way["building"](${south},${west},${north},${east});way["leisure"="park"](${south},${west},${north},${east});way["natural"="water"](${south},${west},${north},${east});node["name"]["tourism"](${south},${west},${north},${east});node["name"]["historic"](${south},${west},${north},${east});node["name"]["amenity"~"university|museum|theatre|library|place_of_worship|hospital|stadium"](${south},${west},${north},${east});node["name"]["man_made"="tower"](${south},${west},${north},${east});node["name"]["public_transport"="station"](${south},${west},${north},${east});way["name"]["tourism"](${south},${west},${north},${east});way["name"]["historic"](${south},${west},${north},${east});way["name"]["amenity"~"university|museum|theatre|library|place_of_worship|hospital|stadium"](${south},${west},${north},${east});way["name"]["man_made"="tower"](${south},${west},${north},${east});way["name"]["public_transport"="station"](${south},${west},${north},${east}););out body geom;`;
  let lastError;
  for(const endpoint of ENDPOINTS){
    try{
      const response=await fetch(endpoint,{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded;charset=UTF-8'},body:'data='+encodeURIComponent(query),signal:AbortSignal.timeout(42000)});
      if(!response.ok)throw new Error('Overpass HTTP '+response.status);
      const data=await response.json();
      if(!Array.isArray(data.elements))throw new Error('Некорректный ответ карты');
      return data.elements;
    }catch(error){lastError=error}
  }
  throw lastError||new Error('Серверы OpenStreetMap недоступны');
}
export async function loadRealMap(group,place,materials){
  const area=AREAS[place]||AREAS.dushanbe;
  const elements=await requestOverpass(area.bbox);
  const roadMat=new THREE.MeshStandardMaterial({color:0x45494b,roughness:1,side:THREE.DoubleSide});
  const parkMat=new THREE.MeshStandardMaterial({color:0x66845d,roughness:1});
  const waterMat=new THREE.MeshStandardMaterial({color:0x5b9eae,roughness:.45});
  let roads=0,buildings=0,parks=0,pois=0;
  const buildingWays=[];
  for(const el of elements){
    const tags=el.tags||{};
    const isPoi=Boolean(tags.name&&(tags.tourism||tags.historic||tags.amenity||tags.man_made==='tower'||tags.public_transport==='station'));
    if(isPoi&&pois<120){
      let lat=el.lat,lon=el.lon;
      if((!Number.isFinite(lat)||!Number.isFinite(lon))&&Array.isArray(el.geometry)&&el.geometry.length){
        lat=el.geometry.reduce((sum,p)=>sum+p.lat,0)/el.geometry.length;
        lon=el.geometry.reduce((sum,p)=>sum+p.lon,0)/el.geometry.length;
      }
      if(Number.isFinite(lat)&&Number.isFinite(lon)&&makePoi(group,localPoint(lat,lon,area.center),tags))pois++;
    }
    if(el.type!=='way'||!Array.isArray(el.geometry)||el.geometry.length<2)continue;
    const points=el.geometry.map(p=>({...localPoint(p.lat,p.lon,area.center),lat:p.lat,lon:p.lon}));
    if(tags.highway){
      const mesh=makeRibbon(points,roadWidth(tags.highway),roadMat);
      if(mesh){group.add(mesh);roads++}
    }else if(tags.building){
      if(points.length>=4)buildingWays.push({points,tags});
    }else if(tags.leisure==='park'||tags.natural==='water'){
      if(points.length<4)continue;
      const shape=new THREE.Shape();points.forEach((p,i)=>i?shape.lineTo(p.x,p.north):shape.moveTo(p.x,p.north));shape.closePath();
      const mesh=new THREE.Mesh(new THREE.ShapeGeometry(shape),tags.natural==='water'?waterMat:parkMat);
      mesh.rotation.x=-Math.PI/2;mesh.position.y=.035;group.add(mesh);parks++;
    }
  }
  // Buildings are deliberately capped to keep mobile GPUs responsive.
  const stride=Math.max(1,Math.ceil(buildingWays.length/2600));
  for(let i=0;i<buildingWays.length;i+=stride){
    const item=buildingWays[i],mesh=makeBuilding(item.points,item.tags,materials);
    if(mesh){group.add(mesh);buildings++}
  }
  return {roads,buildings,parks,pois,total:elements.length,area:area.name};
}
export const mapAreas=AREAS;
