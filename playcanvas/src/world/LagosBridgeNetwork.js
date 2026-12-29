import * as pc from "https://cdn.jsdelivr.net/npm/playcanvas@2.24.2/build/playcanvas.mjs";
import { RoadSpline } from "./RoadSpline.js";
import { TrafficLane, TrafficLaneNetwork } from "../traffic/TrafficLane.js";

/**
 * First-pass Lagos bridge blockout.
 * Video reference mapping from the project brief:
 * - Lekki–Ikoyi Link Bridge: cable-stayed signature crossing.
 * - Third Mainland Bridge/interchange: long elevated deck with branching ramps.
 *
 * These are gameplay-scale greybox layouts, not survey-accurate reconstructions.
 */
export class LagosBridgeNetwork {
  constructor(app) {
    if (!app) throw new Error("LagosBridgeNetwork requires a PlayCanvas Application.");
    this.app = app;
    this.root = new pc.Entity("Lagos Bridge Network");
    app.root.addChild(this.root);
    this.roads = [];
    this.lanes = new TrafficLaneNetwork();
    this.materials = this.makeMaterials();
  }

  makeMaterials() {
    const make = (name, color, metalness = 0.05) => {
      const material = new pc.StandardMaterial();
      material.name = name;
      material.diffuse.copy(color);
      material.metalness = metalness;
      material.gloss = 0.28;
      material.update();
      return material;
    };
    return {
      concrete: make("Bridge pale concrete", new pc.Color(0.58, 0.60, 0.59)),
      steel: make("Bridge structural steel", new pc.Color(0.20, 0.25, 0.29), 0.55),
      cable: make("Bridge stay cables", new pc.Color(0.76, 0.78, 0.77), 0.4),
      asphalt: make("Bridge asphalt", new pc.Color(0.105, 0.125, 0.15))
    };
  }

  addBeam(name, start, end, thickness, material) {
    const a = start.clone();
    const b = end.clone();
    const delta = b.clone().sub(a);
    const length = delta.length();
    const beam = new pc.Entity(name);
    beam.addComponent("render", { type: "box" });
    beam.render.material = material;
    this.root.addChild(beam);
    beam.setPosition(a.clone().add(b).mulScalar(0.5));
    beam.setLocalScale(thickness, thickness, length);
    beam.lookAt(b);
    return beam;
  }

  addPylon(name, x, baseY, z, height, spread = 8) {
    // Two tapered-looking legs and a cross beam form the recognizable tower silhouette.
    const leftBase = new pc.Vec3(x - spread, baseY, z);
    const rightBase = new pc.Vec3(x + spread, baseY, z);
    const crownLeft = new pc.Vec3(x - 1.0, baseY + height, z);
    const crownRight = new pc.Vec3(x + 1.0, baseY + height, z);
    this.addBeam(name + " left leg", leftBase, crownLeft, 1.05, this.materials.concrete);
    this.addBeam(name + " right leg", rightBase, crownRight, 1.05, this.materials.concrete);
    this.addBeam(name + " crown", crownLeft, crownRight, 0.85, this.materials.concrete);
    return new pc.Vec3(x, baseY + height, z);
  }

  addStayCables(prefix, pylonTop, deckPoints, count = 7) {
    for (let i = 0; i < count; i++) {
      const t = (i + 1) / (count + 1);
      const index = Math.min(deckPoints.length - 1, Math.floor(t * deckPoints.length));
      const target = deckPoints[index].clone();
      target.y += 0.35;
      this.addBeam(prefix + " stay cable " + i, pylonTop, target, 0.075, this.materials.cable);
    }
  }

  buildLekkiIkoyiLink() {
    // Ground-to-deck approach joins the existing Marina boulevard to the bridge.
    const approachPoints = [
      new pc.Vec3(0, 0.08, 22),
      new pc.Vec3(0.5, 0.28, 30),
      new pc.Vec3(2.0, 0.72, 36),
      new pc.Vec3(4, 1.2, 42)
    ];
    const approach = new RoadSpline(this.app, {
      name: "Marina to Lekki–Ikoyi Bridge Approach",
      points: approachPoints,
      width: 13,
      thickness: 0.42,
      segmentsPerSpan: 8,
      barriers: false,
      collision: false,
      roadColor: new pc.Color(0.105, 0.12, 0.14)
    });
    approach.root.reparent(this.root);
    approach.build();
    this.roads.push(approach);

    const points = [
      new pc.Vec3(4, 1.2, 42),
      new pc.Vec3(15, 2.2, 52),
      new pc.Vec3(29, 4.0, 63),
      new pc.Vec3(44, 4.8, 76),
      new pc.Vec3(59, 3.2, 89),
      new pc.Vec3(72, 1.5, 101)
    ];
    const road = new RoadSpline(this.app, {
      name: "Lekki–Ikoyi Link Bridge Deck",
      points,
      width: 15,
      thickness: 0.55,
      segmentsPerSpan: 8,
      bankDegrees: 1.5,
      barriers: true,
      collision: false,
      roadColor: new pc.Color(0.105, 0.12, 0.14),
      barrierColor: new pc.Color(0.52, 0.55, 0.55)
    });
    road.root.reparent(this.root);
    road.build();
    this.roads.push(road);

    const towerTop = this.addPylon(
      "Lekki Ikoyi cable stay pylon", 38, 4.5, 70, 24, 6
    );
    this.addStayCables("Lekki Ikoyi", towerTop, points, 9);

    const lane = new TrafficLane({
      id: "lekki-ikoyi-eastbound",
      points,
      speedLimitKph: 50,
      laneWidth: 3.5
    });
    // Return carriageway runs parallel on the opposite side of the bridge deck.
    const returnBridgePoints = [
      new pc.Vec3(75.5, 1.5, 101),
      new pc.Vec3(62.5, 3.2, 89),
      new pc.Vec3(47.5, 4.8, 76),
      new pc.Vec3(32.5, 4.0, 63),
      new pc.Vec3(18.5, 2.2, 52),
      new pc.Vec3(7.5, 1.2, 42)
    ];
    const returnBridgeLane = this.lanes.add(new TrafficLane({
      id: "lekki-ikoyi-westbound",
      points: returnBridgePoints,
      speedLimitKph: 50,
      laneWidth: 3.5
    }));
    const marinaPoints = [
      new pc.Vec3(-3.1, 0.16, -42),
      new pc.Vec3(-3.1, 0.16, -20),
      new pc.Vec3(-2.0, 0.16, 2),
      new pc.Vec3(-0.8, 0.16, 22)
    ];
    const marinaLane = this.lanes.add(new TrafficLane({
      id: "marina-eastbound",
      points: marinaPoints,
      speedLimitKph: 45,
      laneWidth: 3.3
    }));
    const approachLane = this.lanes.add(new TrafficLane({
      id: "marina-to-lekki-ikoyi-approach",
      points: approachPoints,
      speedLimitKph: 35,
      laneWidth: 3.4
    }));
    const marinaReturnPoints = [
      new pc.Vec3(3.1, 0.16, 22),
      new pc.Vec3(4.0, 0.16, 2),
      new pc.Vec3(4.1, 0.16, -20),
      new pc.Vec3(4.1, 0.16, -42)
    ];
    const marinaReturnLane = this.lanes.add(new TrafficLane({
      id: "marina-westbound",
      points: marinaReturnPoints,
      speedLimitKph: 45,
      laneWidth: 3.3
    }));
    const returnApproachPoints = [
      new pc.Vec3(7.5, 1.2, 42),
      new pc.Vec3(5.5, 0.72, 36),
      new pc.Vec3(4.0, 0.28, 30),
      new pc.Vec3(3.1, 0.08, 22)
    ];
    const returnApproachLane = this.lanes.add(new TrafficLane({
      id: "lekki-ikoyi-to-marina-return-approach",
      points: returnApproachPoints,
      speedLimitKph: 35,
      laneWidth: 3.4
    }));
    this.lanes.add(lane);
    marinaLane.connect(approachLane);
    approachLane.connect(lane);
    returnBridgeLane.connect(returnApproachLane);
    returnApproachLane.connect(marinaReturnLane);
    return lane;
  }

  /**
   * Returns the deck height when a world position is over one of this network's
   * drivable spline surfaces; otherwise returns null.
   */
  getSurfaceHeightAt(x, z) {
    let best = null;
    let bestDistance = Infinity;
    for (const road of this.roads) {
      const samples = road.samples;
      const halfWidth = road.options.width * 0.5;
      for (let i = 0; i < samples.length - 1; i++) {
        const a = samples[i];
        const b = samples[i + 1];
        const dx = b.x - a.x;
        const dz = b.z - a.z;
        const lengthSq = dx * dx + dz * dz;
        if (lengthSq < 0.0001) continue;
        const t = pc.math.clamp(((x - a.x) * dx + (z - a.z) * dz) / lengthSq, 0, 1);
        const px = a.x + dx * t;
        const pz = a.z + dz * t;
        const distance = Math.hypot(x - px, z - pz);
        if (distance <= halfWidth - 0.65 && distance < bestDistance) {
          bestDistance = distance;
          best = a.y + (b.y - a.y) * t;
        }
      }
    }
    return best;
  }

  buildThirdMainlandInterchange() {
    const mainPoints = [
      new pc.Vec3(-105, 8, 118),
      new pc.Vec3(-70, 8.8, 119),
      new pc.Vec3(-32, 9.4, 121),
      new pc.Vec3(8, 9.0, 124),
      new pc.Vec3(48, 8.2, 128),
      new pc.Vec3(88, 7.5, 132)
    ];
    const mainRoad = new RoadSpline(this.app, {
      name: "Third Mainland Bridge Elevated Deck",
      points: mainPoints,
      width: 18,
      thickness: 0.65,
      segmentsPerSpan: 10,
      bankDegrees: 0.35,
      barriers: true,
      collision: false,
      roadColor: new pc.Color(0.11, 0.13, 0.15),
      barrierColor: new pc.Color(0.48, 0.50, 0.50)
    });
    mainRoad.root.reparent(this.root);
    mainRoad.build();
    this.roads.push(mainRoad);

    // Repeated piers beneath the long deck.
    for (let i = 0; i <= 10; i++) {
      const t = i / 10;
      const x = -100 + t * 184;
      const z = 118 + t * 14;
      const pier = new pc.Entity("Third Mainland support pier " + i);
      pier.addComponent("render", { type: "cylinder" });
      pier.render.material = this.materials.concrete;
      this.root.addChild(pier);
      pier.setPosition(x, 3.7, z);
      pier.setLocalScale(1.6, 7.4, 1.6);
    }

    const rampNorth = [
      new pc.Vec3(-34, 9.2, 121),
      new pc.Vec3(-42, 7.5, 139),
      new pc.Vec3(-54, 5.2, 154),
      new pc.Vec3(-70, 2.0, 164)
    ];
    const rampSouth = [
      new pc.Vec3(12, 9.0, 124),
      new pc.Vec3(24, 7.1, 143),
      new pc.Vec3(39, 4.5, 157),
      new pc.Vec3(58, 1.4, 166)
    ];

    for (const [name, points] of [
      ["Third Mainland north interchange ramp", rampNorth],
      ["Third Mainland south interchange ramp", rampSouth]
    ]) {
      const ramp = new RoadSpline(this.app, {
        name,
        points,
        width: 9,
        thickness: 0.48,
        segmentsPerSpan: 8,
        bankDegrees: 2,
        barriers: true,
        collision: false,
        roadColor: new pc.Color(0.105, 0.12, 0.14),
        barrierColor: new pc.Color(0.48, 0.50, 0.50)
      });
      ramp.root.reparent(this.root);
      ramp.build();
      this.roads.push(ramp);
    }

    // Ground approaches let the player enter either interchange ramp from the city terrain.
    const northApproach = [
      new pc.Vec3(-70, 0.08, 180),
      new pc.Vec3(-70, 0.65, 172),
      new pc.Vec3(-70, 2.0, 164)
    ];
    const southApproach = [
      new pc.Vec3(58, 0.08, 180),
      new pc.Vec3(58, 0.72, 173),
      new pc.Vec3(58, 1.4, 166)
    ];
    for (const [name, points] of [
      ["Third Mainland north ground approach", northApproach],
      ["Third Mainland south ground approach", southApproach]
    ]) {
      const approach = new RoadSpline(this.app, {
        name,
        points,
        width: 9,
        thickness: 0.4,
        segmentsPerSpan: 8,
        barriers: false,
        collision: false,
        roadColor: new pc.Color(0.105, 0.12, 0.14)
      });
      approach.root.reparent(this.root);
      approach.build();
      this.roads.push(approach);
    }

    const mainLane = this.lanes.add(new TrafficLane({
      id: "third-mainland-mainline",
      points: mainPoints,
      speedLimitKph: 80,
      laneWidth: 3.6
    }));
    const returnMainPoints = [
      new pc.Vec3(88, 7.5, 135.8),
      new pc.Vec3(48, 8.2, 131.8),
      new pc.Vec3(8, 9.0, 127.8),
      new pc.Vec3(-32, 9.4, 124.8),
      new pc.Vec3(-70, 8.8, 122.8),
      new pc.Vec3(-105, 8, 121.8)
    ];
    const returnMainLane = this.lanes.add(new TrafficLane({
      id: "third-mainland-return-mainline",
      points: returnMainPoints,
      speedLimitKph: 80,
      laneWidth: 3.6
    }));
    const northLane = this.lanes.add(new TrafficLane({
      id: "third-mainland-north-ramp",
      points: rampNorth,
      speedLimitKph: 40,
      laneWidth: 3.2
    }));
    const southLane = this.lanes.add(new TrafficLane({
      id: "third-mainland-south-ramp",
      points: rampSouth,
      speedLimitKph: 40,
      laneWidth: 3.2
    }));
    const northAccessLane = this.lanes.add(new TrafficLane({
      id: "third-mainland-north-ground-approach",
      points: northApproach,
      speedLimitKph: 30,
      laneWidth: 3.2
    }));
    const southAccessLane = this.lanes.add(new TrafficLane({
      id: "third-mainland-south-ground-approach",
      points: southApproach,
      speedLimitKph: 30,
      laneWidth: 3.2
    }));

    // Opposite-direction ramps carry return traffic down from the elevated deck.
    const northReturnRamp = this.lanes.add(new TrafficLane({
      id: "third-mainland-north-return-ramp",
      points: rampNorth.slice().reverse(),
      speedLimitKph: 40,
      laneWidth: 3.2
    }));
    const southReturnRamp = this.lanes.add(new TrafficLane({
      id: "third-mainland-south-return-ramp",
      points: rampSouth.slice().reverse(),
      speedLimitKph: 40,
      laneWidth: 3.2
    }));
    const northReturnAccess = this.lanes.add(new TrafficLane({
      id: "third-mainland-north-return-ground-approach",
      points: northApproach.slice().reverse(),
      speedLimitKph: 30,
      laneWidth: 3.2
    }));
    const southReturnAccess = this.lanes.add(new TrafficLane({
      id: "third-mainland-south-return-ground-approach",
      points: southApproach.slice().reverse(),
      speedLimitKph: 30,
      laneWidth: 3.2
    }));

    mainLane.connect(northLane);
    mainLane.connect(southLane);
    northAccessLane.connect(northLane);
    southAccessLane.connect(southLane);
    returnMainLane.connect(northReturnRamp);
    returnMainLane.connect(southReturnRamp);
    northReturnRamp.connect(northReturnAccess);
    southReturnRamp.connect(southReturnAccess);
    return {
      mainLane, returnMainLane, northLane, southLane,
      northAccessLane, southAccessLane,
      northReturnRamp, southReturnRamp,
      northReturnAccess, southReturnAccess
    };
  }

  build() {
    const lekkiIkoyiLane = this.buildLekkiIkoyiLink();
    const thirdMainland = this.buildThirdMainlandInterchange();
    return { root: this.root, lanes: this.lanes, lekkiIkoyiLane, thirdMainland };
  }

  destroy() {
    for (const road of this.roads) road.destroy();
    this.root.destroy();
    this.roads.length = 0;
  }
}
