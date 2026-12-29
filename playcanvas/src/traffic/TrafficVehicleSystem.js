import * as pc from "https://cdn.jsdelivr.net/npm/playcanvas@2.24.2/build/playcanvas.mjs";

/**
 * Lightweight kinematic traffic for the PlayCanvas greybox.
 * Vehicles follow TrafficLane centerlines and switch to connected lanes.
 * This is visual traffic only: no collision avoidance or traffic physics yet.
 */
export class TrafficVehicleSystem {
  constructor(app, laneNetwork, options = {}) {
    if (!app || !laneNetwork) throw new Error("TrafficVehicleSystem requires an app and lane network.");
    this.app = app;
    this.network = laneNetwork;
    this.maxVehicles = Math.max(1, options.maxVehicles || 12);
    this.vehicles = [];
    this.root = new pc.Entity("Lagos Moving Traffic");
    app.root.addChild(this.root);
    this.materials = this.createMaterials();
    this.spawnDefaults();
  }

  createMaterials() {
    const make = (name, color, metalness = 0.05) => {
      const material = new pc.StandardMaterial();
      material.name = name;
      material.diffuse.copy(color);
      material.metalness = metalness;
      material.gloss = 0.32;
      material.update();
      return material;
    };
    return {
      dark: make("Traffic graphite", new pc.Color(0.055, 0.07, 0.085), 0.18),
      white: make("Traffic pearl", new pc.Color(0.78, 0.80, 0.78), 0.12),
      blue: make("Traffic island blue", new pc.Color(0.055, 0.19, 0.34), 0.18),
      red: make("Traffic danfo red", new pc.Color(0.78, 0.08, 0.045)),
      yellow: make("Traffic danfo yellow", new pc.Color(0.94, 0.61, 0.045)),
      glass: make("Traffic glass", new pc.Color(0.08, 0.18, 0.23), 0.12),
      tyre: make("Traffic tyre", new pc.Color(0.018, 0.02, 0.024)),
      lamp: make("Traffic lamp", new pc.Color(0.98, 0.88, 0.62)),
      tail: make("Traffic tail lamp", new pc.Color(0.72, 0.025, 0.018)),
      chrome: make("Traffic bright alloy", new pc.Color(0.62, 0.68, 0.72), 0.72),
      trim: make("Traffic dark trim", new pc.Color(0.025, 0.032, 0.04), 0.22)
    };
  }

  addBox(parent, name, material, position, scale) {
    const entity = new pc.Entity(name);
    entity.addComponent("render", { type: "box", castShadows: false, receiveShadows: true });
    entity.render.material = material;
    parent.addChild(entity);
    entity.setLocalPosition(position[0], position[1], position[2]);
    entity.setLocalScale(scale[0], scale[1], scale[2]);
    return entity;
  }

  makeVehicle(kind, color, lane, distance, speedFactor = 0.72) {
    const root = new pc.Entity(kind === "danfo" ? "Moving Lagos danfo" : "Moving Lagos car");
    this.root.addChild(root);
    const isBus = kind === "danfo";
    const bodyMat = isBus ? this.materials.yellow : color;
    const length = isBus ? 4.55 : 4.05;
    const width = isBus ? 1.9 : 1.86;
    const bodyHeight = isBus ? 1.42 : 0.82;
    const cabinY = isBus ? 1.78 : 1.53;
    const cabinLength = isBus ? 2.72 : 2.18;

    this.addBox(root, "Lower chassis", this.materials.trim, [0, 0.55, 0], [width * 0.94, 0.25, length * 0.9]);
    this.addBox(root, "Sculpted vehicle body", bodyMat, [0, 0.91, 0], [width, bodyHeight, length]);
    this.addBox(root, "Cabin glazing", this.materials.glass,
      [0, cabinY, -0.24], [width * 0.84, isBus ? 0.7 : 0.68, cabinLength]);
    this.addBox(root, "Front windscreen", this.materials.glass,
      [0, isBus ? 1.35 : 1.27, length * 0.5 + 0.018],
      [width * 0.77, isBus ? 0.56 : 0.48, 0.045]);
    this.addBox(root, "Rear glass", this.materials.glass,
      [0, isBus ? 1.32 : 1.24, -length * 0.5 - 0.018],
      [width * 0.72, 0.42, 0.045]);
    this.addBox(root, "Front bumper", this.materials.chrome,
      [0, 0.43, length * 0.5], [width * 0.98, 0.17, 0.14]);
    this.addBox(root, "Rear bumper", this.materials.chrome,
      [0, 0.43, -length * 0.5], [width * 0.98, 0.17, 0.14]);
    this.addBox(root, "Front grille", this.materials.trim,
      [0, 0.91, length * 0.5 + 0.025], [width * 0.42, 0.27, 0.05]);
    for (let i = 0; i < 4; i++) {
      this.addBox(root, "Grille chrome bar", this.materials.chrome,
        [0, 0.82 + i * 0.06, length * 0.5 + 0.055], [width * 0.38, 0.018, 0.025]);
    }
    for (const x of [-width * 0.34, width * 0.34]) {
      this.addBox(root, "Front headlamp", this.materials.lamp,
        [x, 1.13, length * 0.5 + 0.035], [0.31, 0.17, 0.055]);
      this.addBox(root, "Rear tail lamp", this.materials.tail,
        [x * 1.2, 1.08, -length * 0.5 - 0.035], [0.19, 0.3, 0.055]);
    }
    // Visible pillars and side belt trim give the cabin a less toy-like silhouette.
    for (const side of [-1, 1]) {
      this.addBox(root, "Side window belt trim", this.materials.chrome,
        [side * (width * 0.49), isBus ? 1.34 : 1.25, -0.2], [0.055, 0.065, cabinLength * 0.98]);
      for (const z of [-cabinLength * 0.43, 0, cabinLength * 0.43]) {
        this.addBox(root, "Cabin window pillar", this.materials.trim,
          [side * (width * 0.435), cabinY, z - 0.24], [0.065, isBus ? 0.75 : 0.72, 0.075]);
      }
      this.addBox(root, "Side mirror", bodyMat,
        [side * (width * 0.58), 1.45, length * 0.22], [0.18, 0.14, 0.22]);
      for (const z of [-length * 0.31, length * 0.31]) {
        const wheel = new pc.Entity("Traffic tyre");
        wheel.addComponent("render", { type: "cylinder", castShadows: false });
        wheel.render.material = this.materials.tyre;
        root.addChild(wheel);
        wheel.setLocalPosition(side * width * 0.52, 0.43, z);
        wheel.setLocalScale(0.45, 0.34, 0.45);
        wheel.setLocalEulerAngles(0, 0, 90);
        const hub = new pc.Entity("Alloy wheel hub");
        hub.addComponent("render", { type: "cylinder", castShadows: false });
        hub.render.material = this.materials.chrome;
        wheel.addChild(hub);
        hub.setLocalScale(0.62, 1.035, 0.62);
      }
    }
    if (isBus) {
      this.addBox(root, "Danfo destination board", this.materials.trim,
        [0, 2.19, 0.1], [width * 0.68, 0.19, 0.08]);
      this.addBox(root, "Danfo roof cap", bodyMat,
        [0, 2.28, -0.2], [width * 0.88, 0.12, cabinLength * 0.82]);
    } else {
      this.addBox(root, "Car roof panel", bodyMat,
        [0, 1.91, -0.24], [width * 0.78, 0.12, cabinLength * 0.78]);
    }

    this.vehicles.push({ root, lane, distance, speedFactor, length, kind });
    this.placeVehicle(this.vehicles[this.vehicles.length - 1]);
  }

  placeVehicle(vehicle) {
    const point = vehicle.lane.getPointAtDistance(vehicle.distance);
    const direction = vehicle.lane.getDirectionAtDistance(vehicle.distance);
    if (!point || !direction) return;
    vehicle.root.setPosition(point.x, point.y, point.z);
    vehicle.root.setEulerAngles(0, Math.atan2(direction.x, direction.z) * pc.math.RAD_TO_DEG, 0);
  }

  spawnDefaults() {
    const specs = [
      ["marina-eastbound", 5, "car", this.materials.white, 0.68],
      ["marina-eastbound", 24, "danfo", this.materials.yellow, 0.58],
      ["marina-eastbound", 43, "car", this.materials.blue, 0.74],
      ["lekki-ikoyi-eastbound", 7, "car", this.materials.white, 0.7],
      ["lekki-ikoyi-eastbound", 23, "danfo", this.materials.yellow, 0.55],
      ["third-mainland-mainline", 12, "car", this.materials.red, 0.78],
      ["third-mainland-mainline", 48, "car", this.materials.white, 0.7],
      ["third-mainland-south-ground-approach", 2, "danfo", this.materials.yellow, 0.52],
      ["marina-westbound", 8, "car", this.materials.blue, 0.66],
      ["lekki-ikoyi-westbound", 16, "danfo", this.materials.yellow, 0.54],
      ["third-mainland-return-mainline", 18, "car", this.materials.white, 0.72],
      ["third-mainland-return-mainline", 66, "danfo", this.materials.yellow, 0.56],
      ["third-mainland-north-return-ramp", 5, "car", this.materials.blue, 0.58],
      ["third-mainland-south-return-ramp", 4, "danfo", this.materials.yellow, 0.52],
      ["third-mainland-north-return-ground-approach", 2, "car", this.materials.red, 0.55],
      ["third-mainland-south-return-ground-approach", 2, "danfo", this.materials.yellow, 0.5]
    ];
    for (const [laneId, distance, kind, color, speedFactor] of specs) {
      if (this.vehicles.length >= this.maxVehicles) break;
      const lane = this.network.get(laneId);
      if (lane && lane.length > 0) {
        this.makeVehicle(kind, color, lane, Math.min(distance, lane.length), speedFactor);
      }
    }
  }

  update(dt) {
    const step = Math.min(Math.max(dt, 0), 0.05);

    // Calculate following gaps before moving anything so vehicle order is stable
    // for this frame. This is a lightweight headway model, not collision physics.
    const byLane = new Map();
    for (const vehicle of this.vehicles) {
      if (!byLane.has(vehicle.lane)) byLane.set(vehicle.lane, []);
      byLane.get(vehicle.lane).push(vehicle);
    }

    for (const vehicle of this.vehicles) {
      const laneTraffic = byLane.get(vehicle.lane) || [];
      let nearestAhead = null;
      let nearestGap = Infinity;
      for (const other of laneTraffic) {
        if (other === vehicle) continue;
        const gap = other.distance - vehicle.distance;
        if (gap > 0.01 && gap < nearestGap) {
          nearestGap = gap;
          nearestAhead = other;
        }
      }

      const cruiseFactor = vehicle.speedFactor;
      const safeGap = nearestAhead
        ? (vehicle.length + nearestAhead.length) * 0.5 + 5.5
        : 0;
      let targetFactor = cruiseFactor;
      if (nearestAhead && nearestGap < safeGap * 2.4) {
        const room = Math.max(0, (nearestGap - safeGap) / Math.max(0.1, safeGap * 1.4));
        targetFactor = cruiseFactor * Math.min(1, room);
      }
      vehicle.currentSpeedFactor = vehicle.currentSpeedFactor ?? cruiseFactor;
      vehicle.currentSpeedFactor += (targetFactor - vehicle.currentSpeedFactor) * Math.min(1, step * 2.8);

      const speed = vehicle.lane.getSpeedLimitMetersPerSecond() * vehicle.currentSpeedFactor;
      vehicle.distance += speed * step;

      let transitions = 0;
      while (vehicle.distance >= vehicle.lane.length && transitions < 3) {
        const overflow = vehicle.distance - vehicle.lane.length;
        const next = vehicle.lane.chooseNextLane((lanes) => {
          const preferred = lanes.find((lane) => lane.id.includes("lekki-ikoyi"));
          return preferred || lanes[0];
        });
        if (!next) {
          vehicle.distance = 0;
          break;
        }
        vehicle.lane = next;
        vehicle.distance = overflow;
        vehicle.currentSpeedFactor = cruiseFactor;
        transitions++;
      }
      this.placeVehicle(vehicle);
    }
  }

  destroy() {
    this.root.destroy();
    this.vehicles.length = 0;
  }
}
