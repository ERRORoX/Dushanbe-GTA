import maplibregl from 'https://unpkg.com/maplibre-gl@5.6.2/dist/maplibre-gl.mjs';

const PLACES={
 dushanbe:{center:[68.7800,38.5763],zoom:13.2,name:'ДУШАНБЕ'},
 danghara:{center:[69.3400,38.0958],zoom:14,name:'ДАНГАРА'},
 highway:{center:[69.06,38.30],zoom:11.5,name:'ТРАССА ДУШАНБЕ — ДАНГАРА'}
};
let map,playerMarker,activePlace='dushanbe',satellite=false;

export function initRealMap(){
 const container=document.getElementById('real-map');
 if(!container)return;
 map=new maplibregl.Map({
  container,
  style:'https://tiles.openfreemap.org/styles/liberty',
  center:PLACES.dushanbe.center,
  zoom:PLACES.dushanbe.zoom,
  pitch:55,
  bearing:-12,
  maxPitch:75,
  attributionControl:true
 });
 map.addControl(new maplibregl.NavigationControl({visualizePitch:true}),'bottom-right');
 playerMarker=new maplibregl.Marker({color:'#f0b84e'}).setLngLat(PLACES.dushanbe.center).setPopup(new maplibregl.Popup().setText('Игрок')).addTo(map);
 map.on('load',()=>{
  try{
   const style=map.getStyle();
   const vectorId=Object.keys(style.sources||{}).find(id=>style.sources[id].type==='vector');
   if(vectorId&&!map.getLayer('game-3d-buildings')){
    const firstSymbol=style.layers.find(layer=>layer.type==='symbol');
    map.addLayer({
     id:'game-3d-buildings',source:vectorId,'source-layer':'building',type:'fill-extrusion',
     minzoom:13,
     filter:['any',['has','render_height'],['has','height']],
     paint:{
      'fill-extrusion-color':['interpolate',['linear'],['coalesce',['to-number',['get','render_height']],['to-number',['get','height']],8],0,'#b8b5ad',30,'#8c969d',90,'#64717d'],
      'fill-extrusion-height':['coalesce',['to-number',['get','render_height']],['to-number',['get','height']],8],
      'fill-extrusion-base':['coalesce',['to-number',['get','render_min_height']],['to-number',['get','min_height']],0],
      'fill-extrusion-opacity':0.88
     }
    },firstSymbol?.id);
   }
  }catch(error){console.warn('3D buildings layer unavailable',error)}
 });
 document.getElementById('real-map-close')?.addEventListener('click',closeRealMap);
 document.getElementById('map-style-street')?.addEventListener('click',()=>setBasemap(false));
 document.getElementById('map-style-satellite')?.addEventListener('click',()=>setBasemap(true));
 document.getElementById('map-follow')?.addEventListener('click',()=>{if(playerMarker)map.easeTo({center:playerMarker.getLngLat(),zoom:16,duration:700})});
}
function setBasemap(useSatellite){
 if(!map||satellite===useSatellite)return;
 satellite=useSatellite;
 map.setStyle(useSatellite?{
  version:8,
  sources:{imagery:{type:'raster',tiles:['https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'],tileSize:256,attribution:'Tiles © Esri — Source: Esri, Maxar, Earthstar Geographics, and the GIS User Community',maxzoom:19}},
  layers:[{id:'imagery',type:'raster',source:'imagery'}]
 }:'https://tiles.openfreemap.org/styles/liberty');
 document.getElementById('map-style-street')?.classList.toggle('active',!useSatellite);
 document.getElementById('map-style-satellite')?.classList.toggle('active',useSatellite);
}
export function openRealMap(place=activePlace){
 if(!map)initRealMap();
 activePlace=PLACES[place]?place:'dushanbe';
 const overlay=document.getElementById('real-map-overlay');
 if(overlay)overlay.hidden=false;
 if(map){map.resize();map.easeTo({center:PLACES[activePlace].center,zoom:PLACES[activePlace].zoom,pitch:55,duration:650})}
}
export function closeRealMap(){const overlay=document.getElementById('real-map-overlay');if(overlay)overlay.hidden=true}
export function setRealMapPlace(place){
 if(!PLACES[place])return;
 activePlace=place;
 if(map)map.easeTo({center:PLACES[place].center,zoom:PLACES[place].zoom,duration:700});
}
export function updateRealMapPlayer(x,z,place=activePlace){
 if(!map||!playerMarker)return;
 const p=PLACES[place]||PLACES.dushanbe;
 const lat=p.center[1]-z/110540;
 const lon=p.center[0]+x/(111320*Math.cos(p.center[1]*Math.PI/180));
 playerMarker.setLngLat([lon,lat]);
}
