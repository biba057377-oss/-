# Rust-inspired OBJ asset pack

This is an original, lightweight survival-game asset starter pack inspired by the broad visual language of Rust.
It is NOT ripped from or an official asset dump from Facepunch/Rust. Models are intentionally low-poly and modular.

## Contents
- models/: OBJ geometry
- materials/: MTL material definitions
- textures/: tileable 512x512 PNG texture maps
- manifest.json: asset inventory and scale notes

## Browser usage (Three.js)
```js
const loader = new THREE.OBJLoader();
const object = await loader.loadAsync('/assets/models/rust_ak_style_rifle.obj');
scene.add(object);
```
Serve the folder over HTTP (for example, from your game project's public/assets directory).
OBJ files refer to MTL files; load the matching MTL with MTLLoader first if you want textures:
```js
const mtlLoader = new THREE.MTLLoader();
const materials = await mtlLoader.loadAsync('/assets/materials/metal.mtl');
materials.preload();
const loader = new THREE.OBJLoader();
loader.setMaterials(materials);
const model = await loader.loadAsync('/assets/models/rust_ak_style_rifle.obj');
```
For a production project, pack separate material variants or combine the MTLs as needed.
All meshes use approximate game-prop dimensions; adjust scale/origin and add collision proxies in your engine.
