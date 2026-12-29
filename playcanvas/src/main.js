import * as pc from "https://cdn.jsdelivr.net/npm/playcanvas@2.24.2/build/playcanvas.mjs";
import { LagosBridgeNetwork } from "./world/LagosBridgeNetwork.js?v=3";
import { TrafficVehicleSystem } from "./traffic/TrafficVehicleSystem.js?v=5";
import { stepVehicleDynamics, GIDI_CRUISER_PROFILE } from "./vehicles/VehicleDynamics.js?v=3";
import { getMobileQualityProfile } from "./config/MobileQuality.js?v=1";
import { stepWheelSuspension } from "./vehicles/VehicleSuspension.js?v=1";
import { StoryMission } from "./story/StoryMission.js?v=1";

const canvas = document.getElementById("application-canvas");
const app = new pc.Application(canvas);
const QUALITY = getMobileQualityProfile();
app.graphicsDevice.maxPixelRatio = Math.min(window.devicePixelRatio || 1, QUALITY.maxPixelRatio);
app.setCanvasFillMode(pc.FILLMODE_FILL_WINDOW);
app.setCanvasResolution(pc.RESOLUTION_AUTO);
window.addEventListener("resize", () => app.resizeCanvas());
app.start();

app.scene.ambientLight = new pc.Color(0.72, 0.74, 0.78);
app.scene.fog.type = pc.FOG_LINEAR;
app.scene.fog.color = new pc.Color(0.68, 0.75, 0.82);
app.scene.fog.start = 145;
app.scene.fog.end = QUALITY.fogEnd;

const mats = {};
function material(name, r, g, b, roughness = 0.85, metalness = 0) {
  const mat = new pc.StandardMaterial();
  mat.name = name;
  mat.diffuse.set(r, g, b);
  mat.gloss = 1 - roughness;
  mat.metalness = metalness;
  mat.update();
  mats[name] = mat;
  return mat;
}

const MAT = {
  asphalt: material("Warm asphalt", 0.12, 0.15, 0.18),
  roadLine: material("Road marking", 0.91, 0.83, 0.63),
  concrete: material("Concrete", 0.37, 0.40, 0.41),
  sidewalk: material("Pavement", 0.49, 0.48, 0.43),
  grass: material("Tropical verge", 0.16, 0.29, 0.19),
  glass: material("Blue reflective glass", 0.12, 0.24, 0.31, 0.26, 0.18),
  glassLit: material("Warm tower windows", 0.76, 0.59, 0.34, 0.3),
  white: material("Warm white", 0.81, 0.82, 0.79),
  dark: material("Deep charcoal", 0.035, 0.045, 0.06, 0.28, 0.12),
  vehiclePaint: material("Gidi deep emerald metallic paint", 0.035, 0.16, 0.12, 0.24, 0.58),
  black: material("Tyre rubber", 0.018, 0.022, 0.026),
  silver: material("Brushed alloy", 0.48, 0.53, 0.58, 0.22, 0.72),
  purple: material("Gidi purple accent", 0.32, 0.11, 0.55, 0.3, 0.25),
  purpleGlow: material("Purple cabin glow", 0.48, 0.16, 0.82),
  skin: material("Warm skin tone", 0.48, 0.27, 0.16),
  shirt: material("Karo streetwear", 0.12, 0.15, 0.20),
  trousers: material("Dark trousers", 0.055, 0.065, 0.08),
  palm: material("Palm green", 0.12, 0.28, 0.15),
  trunk: material("Palm trunk", 0.28, 0.17, 0.10),
  yellow: material("Danfo yellow", 0.92, 0.62, 0.04),
  red: material("Tail light", 0.65, 0.035, 0.025),
  headlamp: material("Headlamp", 0.95, 0.86, 0.58),
  water: material("Lagos lagoon", 0.035, 0.20, 0.29, 0.18, 0.2),
  sign: material("Marina sign", 0.035, 0.12, 0.13),
  gold: material("Checkpoint gold", 0.92, 0.58, 0.12, 0.28, 0.3),
  suit: material("Karo tailored charcoal suit", 0.24, 0.27, 0.29, 0.78),
  shirtWhite: material("Karo ivory dress shirt", 0.82, 0.82, 0.77, 0.7),
  tie: material("Karo deep burgundy tie", 0.22, 0.035, 0.045, 0.55),
  tileDark: material("Lobby charcoal stone tile", 0.19, 0.20, 0.20, 0.78),
  tileLight: material("Lobby pale limestone tile", 0.62, 0.60, 0.55, 0.82),
  bronze: material("Entrance brushed bronze", 0.34, 0.22, 0.11, 0.28, 0.72),
  hedge: material("Trimmed tropical hedge", 0.10, 0.22, 0.11, 0.95),
  bollard: material("Brushed stone security bollard", 0.29, 0.28, 0.24, 0.35, 0.35),
};

function addShape(parent, name, type, mat, pos, scale, angles = [0, 0, 0]) {
  const e = new pc.Entity(name);
  e.addComponent("render", { type, castShadows: true, receiveShadows: true });
  if (mat) e.render.material = mat;
  parent.addChild(e);
  e.setLocalPosition(pos[0], pos[1], pos[2]);
  e.setLocalScale(scale[0], scale[1], scale[2]);
  e.setLocalEulerAngles(angles[0], angles[1], angles[2]);
  return e;
}

function addBox(parent, name, mat, pos, scale, angles) {
  return addShape(parent, name, "box", mat, pos, scale, angles);
}

function addCylinder(parent, name, mat, pos, scale, angles) {
  return addShape(parent, name, "cylinder", mat, pos, scale, angles);
}

const ground = addBox(app.root, "City terrain", MAT.grass, [0, -0.45, 42], [310, 0.8, 300]);
addBox(app.root, "Marina boulevard asphalt", MAT.asphalt, [0, 0.02, 34], [19, 0.12, 160]);
addBox(app.root, "Left pavement", MAT.sidewalk, [-11.2, 0.06, 34], [3.2, 0.22, 160]);
addBox(app.root, "Right pavement", MAT.sidewalk, [11.2, 0.06, 34], [3.2, 0.22, 160]);
addBox(app.root, "Left curb", MAT.concrete, [-9.55, 0.16, 34], [0.18, 0.28, 160]);
addBox(app.root, "Right curb", MAT.concrete, [9.55, 0.16, 34], [0.18, 0.28, 160]);

for (let z = -38; z < 108; z += 8) {
  addBox(app.root, "Dashed road centre line", MAT.roadLine, [0, 0.105, z], [0.16, 0.025, 3.8]);
}
for (let z = -38; z < 108; z += 12) {
  addBox(app.root, "Road edge dash", MAT.roadLine, [-8.9, 0.105, z], [0.09, 0.02, 5.2]);
  addBox(app.root, "Road edge dash", MAT.roadLine, [8.9, 0.105, z], [0.09, 0.02, 5.2]);
}

const sun = new pc.Entity("Late afternoon sun");
sun.addComponent("light", {
  type: "directional",
  color: new pc.Color(1, 0.84, 0.68),
  intensity: 1.25,
  castShadows: false
});
sun.setEulerAngles(42, 28, 0);
app.root.addChild(sun);

function makeBuilding(x, z, width, depth, height, wallMat, name) {
  // Detailed modular Lagos high-rise facade: recessed glazing, vertical fins,
  // floor bands, balcony rails and an active street-level frontage.
  const root = new pc.Entity(name);
  app.root.addChild(root);
  root.setPosition(x, 0, z);
  addBox(root, name + " main structure", wallMat, [0, height / 2, 0], [width, height, depth]);

  const roadSide = x < 0 ? 1 : -1;
  const faceX = roadSide * (width / 2 + 0.055);
  const glassRows = Math.min(8, Math.max(3, Math.floor((height - 4) / 3.05)));
  const glassCols = Math.min(5, Math.max(3, Math.floor(depth / 2.8)));
  const windowWidth = Math.max(0.9, (depth - 3.2) / glassCols * 0.72);

  // Continuous shadow gaps and floor slabs make the facade read as architecture.
  for (let floor = 1; floor <= glassRows; floor++) {
    const y = floor * 3.0;
    if (y > height - 1.5) break;
    addBox(root, name + " horizontal floor band", MAT.concrete,
      [roadSide * (width / 2 + 0.11), y, 0], [0.16, 0.16, depth + 0.15]);
  }

  for (let row = 0; row < glassRows; row++) {
    const y = 2.0 + row * 3.0;
    if (y > height - 1.2) break;
    for (let col = 0; col < glassCols; col++) {
      const zz = -depth / 2 + 1.8 + col * ((depth - 3.6) / Math.max(1, glassCols - 1));
      addBox(root, name + " recessed window", MAT.glass,
        [faceX, y, zz], [0.075, 1.72, windowWidth]);
      addBox(root, name + " window mullion", MAT.silver,
        [faceX + roadSide * 0.055, y, zz], [0.045, 1.72, 0.055]);
      if ((row + col) % 3 === 0) {
        addBox(root, name + " warm interior light", MAT.glassLit,
          [faceX + roadSide * 0.06, y, zz - windowWidth * 0.22],
          [0.035, 1.25, windowWidth * 0.18]);
      }
      // Alternating balconies break up the flat repeated window grid.
      if (row > 0 && (row + col) % 4 === 0) {
        const balconyZ = zz + windowWidth * 0.52;
        addBox(root, name + " balcony slab", MAT.concrete,
          [faceX + roadSide * 0.48, y - 0.92, balconyZ], [0.92, 0.12, windowWidth * 0.9]);
        addBox(root, name + " balcony glass rail", MAT.glass,
          [faceX + roadSide * 0.88, y - 0.48, balconyZ], [0.055, 0.78, windowWidth * 0.88]);
        addBox(root, name + " balcony top rail", MAT.silver,
          [faceX + roadSide * 0.91, y - 0.08, balconyZ], [0.075, 0.055, windowWidth * 0.9]);
      }
    }
  }

  // Vertical architectural fins and corner piers.
  for (let i = 0; i <= 4; i++) {
    const zz = -depth / 2 + i * depth / 4;
    addBox(root, name + " vertical facade fin", MAT.white,
      [faceX + roadSide * 0.12, height / 2, zz], [0.22, height, 0.16]);
  }

  // A visible, glazed commercial ground floor gives the street a human scale.
  addBox(root, name + " retail glazing", MAT.glass,
    [faceX + roadSide * 0.08, 1.65, 0], [0.09, 2.35, depth - 1.2]);
  for (let i = 0; i < 4; i++) {
    const zz = -depth / 2 + 1.2 + i * ((depth - 2.4) / 3);
    addBox(root, name + " shopfront mullion", MAT.silver,
      [faceX + roadSide * 0.15, 1.65, zz], [0.09, 2.35, 0.10]);
  }
  addBox(root, name + " entrance canopy", MAT.dark,
    [faceX + roadSide * 0.65, 2.95, 0], [1.1, 0.16, depth - 0.8]);
  addBox(root, name + " rooftop parapet", MAT.concrete,
    [0, height + 0.42, 0], [width + 0.5, 0.8, depth + 0.5]);
  addBox(root, name + " rooftop plant room", wallMat,
    [0, height + 1.25, -depth * 0.22], [width * 0.42, 1.65, depth * 0.32]);
  for (let i = 0; i < 3; i++) {
    addCylinder(root, name + " rooftop ventilation", MAT.silver,
      [-width * 0.24 + i * width * 0.24, height + 1.1, depth * 0.22],
      [0.32, 0.32, 0.32]);
  }
  return root;
}

const towerMats = [
  material("Sandstone facade", 0.49, 0.43, 0.34),
  material("Lagos warm stone", 0.57, 0.54, 0.47),
  material("VI white concrete", 0.70, 0.70, 0.66),
  material("Smoked tower facade", 0.18, 0.22, 0.26)
];

makeBuilding(-17.5, -5, 11, 17, 18, towerMats[0], "Marina House");
makeBuilding(17.5, -8, 12, 18, 27, towerMats[2], "Island Exchange");
makeBuilding(-18, 22, 12, 18, 33, towerMats[3], "Victoria Tower");
makeBuilding(18.2, 25, 13, 19, 22, towerMats[1], "Crest Residences");
makeBuilding(-18.3, 53, 13, 20, 40, towerMats[2], "Marina Heights");
makeBuilding(18.6, 55, 13, 20, 31, towerMats[0], "Lagos Commercial");
makeBuilding(-19, 83, 14, 22, 24, towerMats[1], "Waterfront Suites");
makeBuilding(19, 86, 14, 23, 37, towerMats[3], "Island Point");

function makePalm(x, z, height = 5.8) {
  const root = new pc.Entity("Lagos palm");
  app.root.addChild(root);
  root.setPosition(x, 0, z);
  addCylinder(root, "Palm trunk", MAT.trunk, [0, height / 2, 0], [0.23, height / 2, 0.23]);
  for (let i = 0; i < 7; i++) {
    const angle = i * (Math.PI * 2 / 7);
    const leaf = addBox(root, "Palm frond", MAT.palm,
      [Math.sin(angle) * 1.05, height + Math.cos(angle) * 0.45, Math.cos(angle) * 1.05],
      [0.20, 0.12, 2.4],
      [Math.cos(angle) * 16, angle * 180 / Math.PI, -Math.sin(angle) * 16]);
  }
}
for (let z = -22; z < 104; z += 19) {
  makePalm(-13.3, z, 5.8 + (z % 2) * 0.2);
  makePalm(13.3, z + 7, 5.5);
}

function makeStreetLamp(x, z) {
  const root = new pc.Entity("Street lamp");
  app.root.addChild(root);
  root.setPosition(x, 0, z);
  addCylinder(root, "Lamp post", MAT.dark, [0, 3.2, 0], [0.11, 3.2, 0.11]);
  addBox(root, "Lamp arm", MAT.dark, [x < 0 ? 0.75 : -0.75, 6.25, 0], [1.5, 0.11, 0.12]);
  addBox(root, "Lamp head", MAT.headlamp, [x < 0 ? 1.45 : -1.45, 6.1, 0], [0.55, 0.16, 0.32]);
}
for (let z = -18; z < 100; z += 27) {
  makeStreetLamp(-10.7, z);
  makeStreetLamp(10.7, z + 12);
}

// A small roadside kiosk gives the blockout a recognisably Lagos street edge.
const kiosk = new pc.Entity("Marina roadside kiosk");
app.root.addChild(kiosk);
kiosk.setPosition(-13.7, 0, 12);
addBox(kiosk, "Kiosk body", MAT.white, [0, 1.3, 0], [2.8, 2.6, 3.8]);
addBox(kiosk, "Kiosk awning", MAT.yellow, [0, 2.72, 0], [3.1, 0.22, 4.1]);
addBox(kiosk, "Kiosk opening", MAT.dark, [1.42, 1.45, 0], [0.06, 1.45, 2.3]);
addBox(kiosk, "Kiosk counter", MAT.trunk, [1.52, 0.82, 0], [0.32, 0.13, 2.45]);
addBox(kiosk, "Kiosk sign", MAT.sign, [0, 2.96, -0.3], [2.4, 0.42, 0.12]);

// A compact Lagos Lagoon edge beyond the first Marina checkpoint.
addBox(app.root, "Lagoon water", MAT.water, [43, -0.24, 53], [46, 0.3, 110]);
addBox(app.root, "Lagoon promenade", MAT.concrete, [19.8, 0.06, 53], [2.1, 0.22, 108]);
for (let z = 5; z < 104; z += 9) {
  addBox(app.root, "Promenade bollard", MAT.dark, [18.8, 0.55, z], [0.16, 1.0, 0.16]);
}
makeBuilding(31, 52, 15, 24, 34, towerMats[2], "Lagoon View Tower");

// Gidi Cruiser — original SUV blockout, designed as Naija City's own vehicle.
const car = new pc.Entity("Gidi Cruiser");
app.root.addChild(car);
car.setPosition(-3.2, 0, 1.5);
const carBody = addBox(car, "Gidi Cruiser body", MAT.vehiclePaint, [0, 1.12, 0], [2.25, 0.82, 4.25]);
addBox(car, "SUV bonnet", MAT.vehiclePaint, [0, 1.55, 1.23], [2.05, 0.22, 1.28]);
addBox(car, "SUV cabin", MAT.vehiclePaint, [0, 2.02, -0.38], [1.78, 0.92, 2.08]);
addBox(car, "SUV roof panel", MAT.vehiclePaint, [0, 2.49, -0.38], [1.72, 0.12, 1.92]);
addBox(car, "SUV left roof rail", MAT.silver, [-0.72, 2.58, -0.38], [0.07, 0.07, 1.72]);
addBox(car, "SUV right roof rail", MAT.silver, [0.72, 2.58, -0.38], [0.07, 0.07, 1.72]);
addBox(car, "Front windscreen", MAT.glass, [0, 2.18, 0.73], [1.62, 0.66, 0.06], [-19, 0, 0]);
addBox(car, "Rear windscreen", MAT.glass, [0, 2.18, -1.42], [1.62, 0.66, 0.06], [19, 0, 0]);
addBox(car, "Left side glass", MAT.glass, [-0.91, 2.15, -0.36], [0.06, 0.55, 1.76]);
addBox(car, "Right side glass", MAT.glass, [0.91, 2.15, -0.36], [0.06, 0.55, 1.76]);
addBox(car, "Front grille surround", MAT.silver, [0, 1.15, 2.14], [1.12, 0.34, 0.08]);
addBox(car, "Front grille insert", MAT.dark, [0, 1.15, 2.195], [0.82, 0.23, 0.035]);
for (let i = 0; i < 5; i++) addBox(car, "Front grille chrome slat", MAT.silver, [0, 1.06 + i * 0.045, 2.22], [0.78, 0.018, 0.025]);
addBox(car, "Left side mirror", MAT.vehiclePaint, [-1.12, 1.92, 0.48], [0.22, 0.16, 0.28]);
addBox(car, "Right side mirror", MAT.vehiclePaint, [1.12, 1.92, 0.48], [0.22, 0.16, 0.28]);
addBox(car, "Front bumper", MAT.silver, [0, 0.68, 2.15], [2.22, 0.18, 0.18]);
addBox(car, "Rear bumper", MAT.silver, [0, 0.68, -2.15], [2.22, 0.18, 0.18]);
addBox(car, "Left headlamp", MAT.headlamp, [-0.82, 1.45, 2.16], [0.37, 0.2, 0.08]);
addBox(car, "Right headlamp", MAT.headlamp, [0.82, 1.45, 2.16], [0.37, 0.2, 0.08]);
addBox(car, "Left tail lamp", MAT.red, [-0.88, 1.38, -2.15], [0.22, 0.43, 0.08]);
addBox(car, "Right tail lamp", MAT.red, [0.88, 1.38, -2.15], [0.22, 0.43, 0.08]);
addBox(car, "Purple lower sill", MAT.purple, [0, 0.61, 0], [1.95, 0.08, 2.8]);
addBox(car, "Purple cabin accent", MAT.purpleGlow, [0, 1.62, -0.42], [1.15, 0.035, 1.35]);
addBox(car, "Front lower air intake", MAT.dark, [0, 0.82, 2.245], [0.92, 0.12, 0.045]);
addBox(car, "Rear number plate", MAT.white, [0, 1.0, -2.205], [0.62, 0.18, 0.035]);
// Original SUV finishing details: door breaks, handles, wheel-arch lips and lower protection.
for (const side of [-1, 1]) {
  addBox(car, "Gidi Cruiser front door seam", MAT.dark, [side * 0.925, 1.42, 0.38], [0.025, 0.56, 0.012]);
  addBox(car, "Gidi Cruiser rear door seam", MAT.dark, [side * 0.925, 1.42, -0.72], [0.025, 0.56, 0.012]);
  addBox(car, "Gidi Cruiser front door handle", MAT.silver, [side * 0.95, 1.55, -0.02], [0.045, 0.055, 0.24]);
  addBox(car, "Gidi Cruiser rear door handle", MAT.silver, [side * 0.95, 1.55, -0.98], [0.045, 0.055, 0.24]);
  addBox(car, "Gidi Cruiser wheel arch upper trim", MAT.dark, [side * 1.105, 0.88, 1.42], [0.055, 0.12, 1.12]);
  addBox(car, "Gidi Cruiser rear wheel arch upper trim", MAT.dark, [side * 1.105, 0.88, -1.42], [0.055, 0.12, 1.12]);
}
addBox(car, "Gidi Cruiser front lower skid plate", MAT.silver, [0, 0.53, 2.12], [1.35, 0.12, 0.12]);
addBox(car, "Gidi Cruiser rear lower skid plate", MAT.silver, [0, 0.53, -2.12], [1.35, 0.12, 0.12]);
addBox(car, "Gidi Cruiser rear window wiper", MAT.dark, [0, 2.48, -1.46], [0.72, 0.035, 0.045]);
addBox(car, "Gidi Cruiser roof antenna", MAT.dark, [0.58, 2.62, -1.08], [0.035, 0.22, 0.035], [12, 0, 0]);
const wheels = [];
const wheelRig = [];
let wheelSpinRadians = 0;
let visualSteer = 0;
for (const x of [-1.12, 1.12]) {
  for (const z of [-1.42, 1.42]) {
    const frontAxle = z > 0;
    const wheel = addCylinder(car, "SUV wheel", MAT.black, [x, 0.39, z], [0.58, 0.46, 0.58], [0, 0, 90]);
    const hub = addCylinder(wheel, "Alloy hub", MAT.silver, [0, 0, 0], [0.52, 1.03, 0.52]);
    wheels.push(wheel);
    wheelRig.push({ wheel, hub, frontAxle, baseX: x, baseY: 0.39, baseZ: z, suspension: { offset: 0 } });
  }
}

// Parked yellow danfo minibus in the side bay.
const danfo = new pc.Entity("Parked Lagos danfo");
app.root.addChild(danfo);
danfo.setPosition(6.4, 0, 17);
addBox(danfo, "Danfo lower body", MAT.yellow, [0, 1.05, 0], [2.05, 1.65, 4.4]);
addBox(danfo, "Danfo roof", MAT.yellow, [0, 2.12, -0.05], [1.95, 0.4, 3.0]);
addBox(danfo, "Danfo windscreen", MAT.glass, [0, 1.72, 2.21], [1.7, 0.67, 0.05]);
addBox(danfo, "Danfo left windows", MAT.glass, [-1.04, 1.68, -0.2], [0.05, 0.72, 2.4]);
addBox(danfo, "Danfo right windows", MAT.glass, [1.04, 1.68, -0.2], [0.05, 0.72, 2.4]);
for (const x of [-1.05, 1.05]) for (const z of [-1.45, 1.42]) {
  addCylinder(danfo, "Danfo tyre", MAT.black, [x, 0.48, z], [0.48, 0.36, 0.48], [0, 0, 90]);
}

// Original danfo identity details: destination board, sliding-door seam and passenger step.
addBox(danfo, "Danfo destination board", MAT.dark, [0, 2.05, 2.24], [1.05, 0.24, 0.07]);
addBox(danfo, "Danfo destination lettering panel", MAT.white, [0, 2.06, 2.285], [0.78, 0.11, 0.025]);
for (const side of [-1, 1]) {
  addBox(danfo, "Danfo sliding door seam", MAT.dark, [side * 1.035, 1.25, -0.55], [0.025, 0.95, 1.22]);
  addBox(danfo, "Danfo passenger step", MAT.silver, [side * 1.12, 0.48, -0.45], [0.18, 0.09, 1.18]);
  addBox(danfo, "Danfo side mirror", MAT.dark, [side * 1.16, 1.82, 1.72], [0.16, 0.13, 0.22]);
}

// Modern Lagos Island office entrance: stone forecourt, bronze-framed glass lobby,
// security bollards and clipped tropical planters based on the user's visual reference.
const lobby = new pc.Entity("Marina modern glass lobby");
app.root.addChild(lobby);
lobby.setPosition(-17.5, 0, -13.5);
addBox(lobby, "Lobby limestone entrance surround", MAT.white, [0, 3.1, 0], [0.55, 6.2, 15.5]);
addBox(lobby, "Lobby recessed dark portal", MAT.dark, [0.31, 2.45, 0], [0.18, 4.9, 7.6]);
addBox(lobby, "Lobby left glass door", MAT.glass, [0.43, 2.42, -1.72], [0.09, 4.55, 3.28]);
addBox(lobby, "Lobby right glass door", MAT.glass, [0.43, 2.42, 1.72], [0.09, 4.55, 3.28]);
addBox(lobby, "Lobby bronze centre stile", MAT.bronze, [0.52, 2.42, 0], [0.08, 4.62, 0.10]);
for (const z of [-3.55, -1.78, 0, 1.78, 3.55]) {
  addBox(lobby, "Lobby bronze mullion", MAT.bronze, [0.51, 2.42, z], [0.07, 4.62, 0.055]);
}
addBox(lobby, "Lobby canopy", MAT.dark, [0.92, 5.15, 0], [1.9, 0.22, 8.2]);
addBox(lobby, "Lobby canopy bronze edge", MAT.bronze, [1.88, 5.12, 0], [0.07, 0.16, 8.25]);
addBox(lobby, "Lobby fascia sign", MAT.sign, [0.42, 5.72, 0], [0.16, 0.42, 5.4]);

const forecourt = new pc.Entity("Limestone and brick forecourt");
app.root.addChild(forecourt);
forecourt.setPosition(-13.25, 0, -13.5);
addBox(forecourt, "Pale limestone forecourt", MAT.tileLight, [0, 0.045, 0], [5.4, 0.12, 17]);
for (let z = -7.5; z <= 7.5; z += 2.5) {
  addBox(forecourt, "Dark brick tile band", MAT.tileDark, [0, 0.112, z], [5.25, 0.025, 0.72]);
  addBox(forecourt, "Pale tile joint", MAT.white, [0, 0.13, z + 0.42], [5.25, 0.018, 0.045]);
}
for (const z of [-6.2, -2.1, 2.1, 6.2]) {
  const post = addCylinder(forecourt, "Stone security bollard", MAT.bollard, [1.85, 0.63, z], [0.32, 0.63, 0.32]);
  addCylinder(post, "Bollard bronze cap", MAT.bronze, [0, 1, 0], [0.34, 0.06, 0.34]);
}
for (const z of [-6.5, 5.6]) {
  addBox(forecourt, "Raised limestone planter", MAT.tileLight, [2.35, 0.48, z], [1.25, 0.85, 4.1]);
  addBox(forecourt, "Clipped green hedge", MAT.hedge, [2.35, 1.08, z], [1.05, 0.48, 3.8]);
}

// Karo — refined procedural story-character blockout.
// The rig stays lightweight for mobile while adding layered tailoring, hands,
// shoes and facial features. Replace this rig with a skinned character asset later.
const player = new pc.Entity("Player — Karo story character");
app.root.addChild(player);
player.setPosition(-8.8, 0, -13.5);
player.setLocalScale(1.08, 1.08, 1.08);
const karoNeck = material("Karo neck", 0.40, 0.21, 0.13);
const karoFaceDetail = material("Karo facial detail", 0.075, 0.045, 0.035);
const karoShoeLeather = material("Karo polished black leather", 0.025, 0.028, 0.032, 0.24, 0.08);
const karoCuff = material("Karo shirt cuff", 0.88, 0.87, 0.81);
addBox(player, "Karo tailored suit jacket", MAT.suit, [0, 1.22, 0], [0.70, 0.86, 0.40]);
addBox(player, "Karo white shirt front", MAT.shirtWhite, [0, 1.29, 0.211], [0.31, 0.68, 0.026]);
addBox(player, "Karo shirt collar", MAT.shirtWhite, [0, 1.68, 0.16], [0.34, 0.16, 0.29]);
addBox(player, "Karo burgundy tie knot", MAT.tie, [0, 1.62, 0.237], [0.10, 0.12, 0.045]);
addShape(player, "Karo burgundy tie blade", "box", MAT.tie, [0, 1.39, 0.239], [0.085, 0.34, 0.035]);
addBox(player, "Karo left suit lapel", MAT.white, [-0.15, 1.51, 0.224], [0.105, 0.32, 0.035], [0, 0, -17]);
addBox(player, "Karo right suit lapel", MAT.white, [0.15, 1.51, 0.224], [0.105, 0.32, 0.035], [0, 0, 17]);
for (const y of [1.22, 1.39]) addShape(player, "Karo jacket button", "sphere", MAT.bronze, [0.12, y, 0.214], [0.035, 0.035, 0.018]);
addShape(player, "Karo neck", "cylinder", karoNeck, [0, 1.76, 0], [0.13, 0.13, 0.13]);
addShape(player, "Karo head", "sphere", MAT.skin, [0, 1.98, 0], [0.31, 0.37, 0.30]);
addShape(player, "Karo hair", "sphere", MAT.dark, [0, 2.17, -0.025], [0.315, 0.17, 0.31]);
addShape(player, "Karo left ear", "sphere", MAT.skin, [-0.30, 1.99, 0], [0.055, 0.09, 0.065]);
addShape(player, "Karo right ear", "sphere", MAT.skin, [0.30, 1.99, 0], [0.055, 0.09, 0.065]);
for (const side of [-1, 1]) {
  addShape(player, "Karo eye", "sphere", karoFaceDetail, [side * 0.105, 2.025, 0.267], [0.035, 0.025, 0.018]);
  addShape(player, "Karo eyebrow", "box", MAT.dark, [side * 0.105, 2.075, 0.267], [0.09, 0.018, 0.025]);
}
addShape(player, "Karo nose", "sphere", MAT.skin, [0, 1.98, 0.295], [0.055, 0.075, 0.06]);
const karoLimbs = {};
for (const side of [-1, 1]) {
  const sideName = side < 0 ? "left" : "right";
  const armPivot = new pc.Entity("Karo " + sideName + " shoulder pivot");
  player.addChild(armPivot);
  armPivot.setLocalPosition(side * 0.35, 1.57, 0);
  addShape(armPivot, "Karo " + sideName + " tailored sleeve", "box", MAT.suit, [0, -0.25, 0], [0.23, 0.61, 0.25]);
  addShape(armPivot, "Karo " + sideName + " shirt cuff", "box", MAT.shirtWhite, [0, -0.53, 0.012], [0.235, 0.09, 0.255]);
  addShape(armPivot, "Karo " + sideName + " hand", "sphere", MAT.skin, [0, -0.66, 0.015], [0.12, 0.15, 0.12]);
  const legPivot = new pc.Entity("Karo " + sideName + " hip pivot");
  player.addChild(legPivot);
  legPivot.setLocalPosition(side * 0.18, 0.78, 0);
  addBox(legPivot, "Karo " + sideName + " tailored trouser", MAT.trousers, [0, -0.25, 0], [0.235, 0.60, 0.26]);
  addBox(legPivot, "Karo " + sideName + " polished shoe", karoShoeLeather, [0, -0.56, 0.12], [0.28, 0.16, 0.43]);
  addBox(legPivot, "Karo " + sideName + " shoe sole", MAT.black, [0, -0.635, 0.13], [0.285, 0.045, 0.44]);
  karoLimbs[sideName + "Arm"] = armPivot;
  karoLimbs[sideName + "Leg"] = legPivot;
}

// Keep the locally-built Karo rig active for reliable procedural walk animation.
// A remote static GLB was loading in a T-pose without an animation controller.
let karoWalkPhase = 0;
let karoMoveAmount = 0;


// Zee and Bami — original lightweight companion character blockouts.
// They are present in the Marina forecourt before the opening drive.
const zeeRig = new pc.Entity("Zee — story companion");
app.root.addChild(zeeRig);
zeeRig.setPosition(-11.45, 0, -10.0);
const zeeJacket = material("Zee cobalt overshirt", 0.055, 0.20, 0.43, 0.72);
const bamiTop = material("Bami rust overshirt", 0.48, 0.16, 0.065, 0.78);
const companionTrousers = material("Companion dark trousers", 0.045, 0.055, 0.075, 0.82);
const companionShoes = material("Companion dark shoes", 0.018, 0.02, 0.024, 0.28);
function buildCompanion(root, shirtMat, style) {
  addBox(root, style + " shirt", shirtMat, [0, 1.18, 0], [0.68, 0.78, 0.38]);
  addShape(root, style + " head", "sphere", MAT.skin, [0, 1.82, 0], [0.28, 0.34, 0.27]);
  addShape(root, style + " hair", "sphere", MAT.dark, [0, 2.02, -0.025], [0.29, 0.16, 0.28]);
  const limbs = {};
  for (const side of [-1, 1]) {
    const arm = new pc.Entity(style + " arm pivot");
    root.addChild(arm);
    arm.setLocalPosition(side * 0.36, 1.53, 0);
    addBox(arm, style + " sleeve", shirtMat, [0, -0.25, 0], [0.20, 0.62, 0.23], [0, 0, side * -9]);
    addShape(arm, style + " hand", "sphere", MAT.skin, [0, -0.62, 0.015], [0.10, 0.13, 0.10]);
    const leg = new pc.Entity(style + " leg pivot");
    root.addChild(leg);
    leg.setLocalPosition(side * 0.17, 0.82, 0);
    addBox(leg, style + " trousers", companionTrousers, [0, -0.25, 0], [0.22, 0.72, 0.25]);
    addBox(leg, style + " shoes", companionShoes, [0, -0.70, 0.10], [0.25, 0.14, 0.38]);
    limbs[side < 0 ? "leftArm" : "rightArm"] = arm;
    limbs[side < 0 ? "leftLeg" : "rightLeg"] = leg;
  }
  return limbs;
}
const zeeLimbs = buildCompanion(zeeRig, zeeJacket, "Zee");

const bamiRig = new pc.Entity("Bami — story companion");
app.root.addChild(bamiRig);
bamiRig.setPosition(-11.65, 0, -17.0);
const bamiLimbs = buildCompanion(bamiRig, bamiTop, "Bami");
\n// Golden arrival marker on Marina Road.
const marker = new pc.Entity("Marina checkpoint");
app.root.addChild(marker);
marker.setPosition(0, 0.15, 77);
addCylinder(marker, "Checkpoint base", MAT.gold, [0, 0, 0], [2.5, 0.09, 2.5]);
addCylinder(marker, "Checkpoint beacon", MAT.gold, [0, 2.2, 0], [0.12, 2.2, 0.12]);
addShape(marker, "Checkpoint crown", "torus", MAT.gold, [0, 4.3, 0], [1.0, 1.0, 1.0], [90, 0, 0]);

// First-pass landmark geometry for the two requested Lagos bridge references.
// This is currently a visual greybox; elevated driving physics and access roads are separate work.
const lagosBridges = new LagosBridgeNetwork(app);
const bridgeBuild = lagosBridges.build();
const traffic = new TrafficVehicleSystem(app, bridgeBuild.lanes, { maxVehicles: QUALITY.maxVehicles });

const camera = new pc.Entity("Third person camera");
camera.addComponent("camera", {
  clearColor: new pc.Color(0.55, 0.63, 0.72),
  fov: 58,
  nearClip: 0.1,
  farClip: QUALITY.farClip
});
app.root.addChild(camera);

let driving = false;
let carSpeed = 0;
let carYaw = 0;
let playerYaw = -Math.PI / 2;
let playerX = -8.8;
let playerZ = -13.5;
let joystickX = 0;
let joystickY = 0;
let joystickPointer = null;

const active = { left: false, right: false, gas: false, brake: false };
const keys = new Set();

const modeText = document.getElementById("modeText");
const speedText = document.getElementById("speedText");
const objective = document.getElementById("objective");
const walletText = document.getElementById("walletText");
const hintText = document.getElementById("hintText");
const enterBtn = document.getElementById("enterBtn");
const driveControls = document.getElementById("driveControls");
const toast = document.getElementById("toast");

let toastTimer = null;
function showToast(message) {
  toast.textContent = message;
  toast.classList.add("show");
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => toast.classList.remove("show"), 2300);
}

const storyMission = new StoryMission({
  objectiveElement: objective,
  walletElement: walletText,
  dialoguePanel: document.getElementById("dialoguePanel"),
  speakerElement: document.getElementById("dialogueSpeaker"),
  lineElement: document.getElementById("dialogueLine"),
  continueButton: document.getElementById("dialogueContinue"),
  onToast: showToast
});
document.getElementById("dialogueContinue").addEventListener("click", () => storyMission.advanceDialogue());
document.getElementById("dialogueContinue").addEventListener("click", () => {
  if (!storyMission.isDialogueOpen()) updateCompanionPrompt();
});
const talkBtn = document.getElementById("talkBtn");
let nearbyCompanion = null;
talkBtn.addEventListener("click", () => {
  if (!driving && nearbyCompanion && !storyMission.isDialogueOpen()) {
    storyMission.startCompanionDialogue(nearbyCompanion);
    talkBtn.hidden = true;
  }
});
let companionWalkPhase = 0;
function updateCompanions(dt) {
  if (!storyMission.companionsFollowing || driving) return;
  companionWalkPhase += dt * 7.2;
  const followers = [
    { rig: zeeRig, limbs: zeeLimbs, trailing: -2.4, lateral: -1.45, phase: 0 },
    { rig: bamiRig, limbs: bamiLimbs, trailing: -3.2, lateral: 1.45, phase: Math.PI * 0.75 }
  ];
  for (const follower of followers) {
    const desiredX = playerX + Math.cos(playerYaw) * follower.lateral + Math.sin(playerYaw) * follower.trailing;
    const desiredZ = playerZ - Math.sin(playerYaw) * follower.lateral + Math.cos(playerYaw) * follower.trailing;
    const position = follower.rig.getPosition();
    const dx = desiredX - position.x;
    const dz = desiredZ - position.z;
    const distance = Math.hypot(dx, dz);
    const moving = distance > 1.05;
    if (moving) {
      const step = Math.min(distance, 4.5 * dt);
      const nextX = position.x + (dx / distance) * step;
      const nextZ = position.z + (dz / distance) * step;
      if (isWalkableAt(nextX, position.z)) position.x = nextX;
      if (isWalkableAt(position.x, nextZ)) position.z = nextZ;
      follower.rig.setPosition(position.x, lagosBridges.getSurfaceHeightAt(position.x, position.z) ?? 0, position.z);
      follower.rig.setEulerAngles(0, Math.atan2(dx, dz) * 180 / Math.PI, 0);
    }
    const gait = moving ? Math.sin(companionWalkPhase + follower.phase) * 25 : 0;
    follower.limbs.leftArm.setLocalEulerAngles(-gait * 0.72, 0, 0);
    follower.limbs.rightArm.setLocalEulerAngles(gait * 0.72, 0, 0);
    follower.limbs.leftLeg.setLocalEulerAngles(gait, 0, 0);
    follower.limbs.rightLeg.setLocalEulerAngles(-gait, 0, 0);
  }
}
function updateCompanionPrompt() {
  if (driving || storyMission.isDialogueOpen()) {
    nearbyCompanion = null;
    talkBtn.hidden = true;
    return;
  }
  const companions = [
    { name: "ZEE", x: -11.45, z: -10.0 },
    { name: "BAMI", x: -11.65, z: -17.0 }
  ];
  const nearest = companions
    .map((person) => ({ ...person, distance: Math.hypot(playerX - person.x, playerZ - person.z) }))
    .sort((a, b) => a.distance - b.distance)[0];
  nearbyCompanion = nearest && nearest.distance <= 5.2 ? nearest.name : null;
  talkBtn.hidden = !nearbyCompanion;
  if (nearbyCompanion) talkBtn.textContent = "TALK TO " + nearbyCompanion;
}

window.addEventListener("keydown", (event) => {
  keys.add(event.code);
  if (["ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight", "Space"].includes(event.code)) event.preventDefault();
  if (event.code === "KeyE" && !event.repeat) toggleVehicle();
});
window.addEventListener("keyup", (event) => keys.delete(event.code));
window.addEventListener("blur", () => {
  keys.clear();
  for (const name of Object.keys(active)) active[name] = false;
});

function setDriveControlsVisible(visible) {
  driveControls.style.display = visible ? "flex" : "none";
  enterBtn.textContent = visible ? "EXIT VEHICLE" : "ENTER GIDI CRUISER";
  modeText.textContent = visible ? "DRIVING" : "ON FOOT";
  hintText.textContent = visible
    ? "W / DRIVE TO ACCELERATE · S / BRAKE · A D TO STEER"
    : "WASD / ARROWS TO WALK · E TO ENTER · DRAG JOYSTICK ON TOUCH";
}

function toggleVehicle() {
  if (!driving) {
    const dx = playerX - car.getPosition().x;
    const dz = playerZ - car.getPosition().z;
    if (Math.hypot(dx, dz) > 6.5) {
      showToast("MOVE CLOSER TO YOUR GIDI CRUISER");
      return;
    }
    driving = true;
    player.enabled = false;
    carSpeed = 0;
    setDriveControlsVisible(true);
    storyMission.onEnterVehicle();
    showToast("GIDI CRUISER READY");
  } else {
    driving = false;
    const p = car.getPosition();
    playerX = p.x + 3.0;
    playerZ = p.z - 0.5;
    const exitSurface = lagosBridges.getSurfaceHeightAt(playerX, playerZ);
    player.setPosition(playerX, exitSurface === null ? 0 : exitSurface, playerZ);
    player.enabled = true;
    carSpeed = 0;
    setDriveControlsVisible(false);

    showToast("YOU LEFT THE VEHICLE");
  }
}
enterBtn.addEventListener("click", toggleVehicle);

document.querySelectorAll("[data-control]").forEach((button) => {
  const name = button.dataset.control;
  const down = (event) => {
    event.preventDefault();
    active[name] = true;
    button.classList.add("active");
    if (button.setPointerCapture) button.setPointerCapture(event.pointerId);
  };
  const up = (event) => {
    event.preventDefault();
    active[name] = false;
    button.classList.remove("active");
  };
  button.addEventListener("pointerdown", down);
  button.addEventListener("pointerup", up);
  button.addEventListener("pointercancel", up);
  button.addEventListener("lostpointercapture", up);
});

const movePad = document.getElementById("movePad");
const moveKnob = document.getElementById("moveKnob");
function updateJoystick(event) {
  const rect = movePad.getBoundingClientRect();
  const cx = rect.left + rect.width / 2;
  const cy = rect.top + rect.height / 2;
  const max = rect.width * 0.34;
  let dx = event.clientX - cx;
  let dy = event.clientY - cy;
  const length = Math.hypot(dx, dy);
  if (length > max) {
    dx = dx / length * max;
    dy = dy / length * max;
  }
  joystickX = dx / max;
  joystickY = -dy / max;
  moveKnob.style.transform = "translate(" + dx + "px," + dy + "px)";
}
movePad.addEventListener("pointerdown", (event) => {
  event.preventDefault();
  joystickPointer = event.pointerId;
  movePad.setPointerCapture(event.pointerId);
  updateJoystick(event);
});
movePad.addEventListener("pointermove", (event) => {
  if (event.pointerId === joystickPointer) updateJoystick(event);
});
function resetJoystick(event) {
  if (event.pointerId !== joystickPointer) return;
  joystickPointer = null;
  joystickX = 0;
  joystickY = 0;
  moveKnob.style.transform = "translate(0,0)";
}
movePad.addEventListener("pointerup", resetJoystick);
movePad.addEventListener("pointercancel", resetJoystick);
movePad.addEventListener("lostpointercapture", resetJoystick);

function key(name) { return keys.has(name); }
function smoothToward(value, target, amount) { return value + (target - value) * Math.min(1, amount); }

function isWalkableAt(x, z) {
  // Keep on the Marina boulevard, its pavements, the glass-lobby forecourt,
  // or an actual bridge/ramp deck. The surrounding green terrain is not walkable.
  const onMarinaStreet = x >= -12.95 && x <= 12.95 && z >= -48 && z <= 114;
  const onLobbyForecourt = x >= -16.25 && x <= -10.15 && z >= -22.2 && z <= -4.8;
  const onBridgeDeck = lagosBridges.getSurfaceHeightAt(x, z) !== null;
  return onMarinaStreet || onLobbyForecourt || onBridgeDeck;
}

function updateWalk(dt) {
  let x = joystickX + (key("KeyD") || key("ArrowRight") ? 1 : 0) - (key("KeyA") || key("ArrowLeft") ? 1 : 0);
  let z = joystickY + (key("KeyW") || key("ArrowUp") ? 1 : 0) - (key("KeyS") || key("ArrowDown") ? 1 : 0);
  const length = Math.hypot(x, z);
  if (length > 1) { x /= length; z /= length; }
  if (length > 0.08) {
    const speed = 6.2;
    karoMoveAmount = Math.min(1, length);
    const nextX = playerX + x * speed * dt;
    const nextZ = playerZ + z * speed * dt;
    // Resolve each axis independently so the player can slide along curbs
    // instead of becoming stuck when one side of the street is blocked.
    if (isWalkableAt(nextX, playerZ)) playerX = nextX;
    if (isWalkableAt(playerX, nextZ)) playerZ = nextZ;
    playerYaw = Math.atan2(x, z);
    const walkSurface = lagosBridges.getSurfaceHeightAt(playerX, playerZ);
    player.setPosition(playerX, walkSurface === null ? 0 : walkSurface, playerZ);
    player.setEulerAngles(0, playerYaw * 180 / Math.PI, 0);
  }
  if (length <= 0.08) karoMoveAmount = 0;
  karoWalkPhase += dt * (5.8 + karoMoveAmount * 5.2);
  const gait = Math.sin(karoWalkPhase) * karoMoveAmount * 28;
  karoLimbs.leftArm.setLocalEulerAngles(gait, 0, 0);
  karoLimbs.rightArm.setLocalEulerAngles(-gait, 0, 0);
  karoLimbs.leftLeg.setLocalEulerAngles(-gait, 0, 0);
  karoLimbs.rightLeg.setLocalEulerAngles(gait, 0, 0);
  const dist = Math.hypot(playerX - car.getPosition().x, playerZ - car.getPosition().z);
  enterBtn.style.opacity = dist < 7.5 ? "1" : "0.55";
  storyMission.updateOnFoot(playerX, playerZ, car.getPosition());
  updateCompanionPrompt();
  updateCompanions(dt);
}

function updateDrive(dt) {
  if (storyMission.isDialogueOpen()) { carSpeed = 0; return; }
  const throttle = (active.gas || key("KeyW") || key("ArrowUp") ? 1 : 0) -
    (active.brake || key("KeyS") || key("ArrowDown") ? 1 : 0);
  const steer = (active.right || key("KeyD") || key("ArrowRight") ? 1 : 0) -
    (active.left || key("KeyA") || key("ArrowLeft") ? 1 : 0);
  const dynamics = stepVehicleDynamics(
    { speed: carSpeed, yaw: carYaw },
    { throttle, steer },
    dt,
    GIDI_CRUISER_PROFILE
  );
  carSpeed = dynamics.speed;
  carYaw = dynamics.yaw;
  const p = car.getPosition();
  const nextX = p.x + Math.sin(carYaw) * carSpeed * dt;
  const nextZ = p.z + Math.cos(carYaw) * carSpeed * dt;
  const boundedX = Math.max(-90, Math.min(90, nextX));
  const boundedZ = Math.max(-50, Math.min(180, nextZ));
  const roadHeight = lagosBridges.getSurfaceHeightAt(boundedX, boundedZ);
  car.setPosition(boundedX, roadHeight === null ? 0 : roadHeight, boundedZ);
  car.setEulerAngles(0, carYaw * 180 / Math.PI, 0);

  // Front axle steering is visually independent from the chassis heading.
  visualSteer += (steer * 0.42 - visualSteer) * Math.min(1, dt * 8);
  wheelSpinRadians += (carSpeed / 0.29) * dt;
  const spinDegrees = wheelSpinRadians * 180 / Math.PI;
  for (const item of wheelRig) {
    const steeringDegrees = item.frontAxle ? visualSteer * 180 / Math.PI : 0;
    const cornerX = boundedX + Math.cos(carYaw) * item.baseX + Math.sin(carYaw) * item.baseZ;
    const cornerZ = boundedZ - Math.sin(carYaw) * item.baseX + Math.cos(carYaw) * item.baseZ;
    const sampledHeight = lagosBridges.getSurfaceHeightAt(cornerX, cornerZ);
    const cornerHeight = sampledHeight === null ? (roadHeight === null ? 0 : roadHeight) : sampledHeight;
    const travelOffset = stepWheelSuspension(item.suspension, cornerHeight,
      roadHeight === null ? 0 : roadHeight, dt, GIDI_CRUISER_PROFILE, item.frontAxle);
    item.wheel.setLocalPosition(item.baseX, item.baseY + travelOffset, item.baseZ);
    item.wheel.setLocalEulerAngles(spinDegrees, steeringDegrees, 90);
  }
  speedText.textContent = String(Math.round(Math.abs(carSpeed) * 3.6));
  const carPosition = car.getPosition();
  storyMission.updateVehicle(carPosition.x, carPosition.z);
}

let cameraReady = false;
function updateCamera(dt = 1 / 60) {
  const target = driving ? car.getPosition() : player.getPosition();
  const yaw = driving ? carYaw : playerYaw;
  // Shoulder-follow framing keeps the character readable while revealing more
  // of the street and architecture, with damped motion instead of hard snapping.
  const distance = driving ? 10.8 : 5.6;
  const height = driving ? 4.8 : 3.0;
  const shoulder = driving ? 0 : 0.72;
  const tx = target.x - Math.sin(yaw) * distance + Math.cos(yaw) * shoulder;
  const tz = target.z - Math.cos(yaw) * distance - Math.sin(yaw) * shoulder;
  const desired = new pc.Vec3(tx, target.y + height, tz);
  if (!cameraReady) {
    camera.setPosition(desired);
    cameraReady = true;
  } else {
    const current = camera.getPosition();
    const blend = 1 - Math.exp(-Math.max(0, dt) * 6.5);
    camera.setPosition(current.lerp(current, desired, blend));
  }
  camera.lookAt(target.x, target.y + (driving ? 1.45 : 1.38), target.z + (driving ? 1.1 : 0.25));
}

let speedTimer = 0;
app.on("update", (dt) => {
  const safeDt = Math.min(dt, 0.05);
  traffic.update(safeDt);
  if (driving) updateDrive(safeDt);
  else {
    updateWalk(safeDt);
    speedTimer += safeDt;
    if (speedTimer > 0.15) { speedText.textContent = "0"; speedTimer = 0; }
  }
  updateCamera(safeDt);
});

setDriveControlsVisible(false);
camera.setPosition(0, 5.2, -13);
camera.lookAt(-1, 1, 2);
showToast("WELCOME TO LAGOS ISLAND");
