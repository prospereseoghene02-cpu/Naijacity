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
      lamp: make("Traffic lamp", new pc.Color(0.9, 0.78, 0.48))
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
    const bodyMat = kind === "danfo" ? this.materials.yellow : color;
    const length = kind === "danfo" ? 4.3 : 3.8;
    const width = kind === "danfo" ? 1.85 : 1.78;
    const height = kind === "danfo" ? 1.45 : 0.78;
    this.addBox(root, "Traffic body", bodyMat, [0, 0.82, 0], [width, height, length]);
    this.addBox(root, "Traffic cabin", kind === "danfo" ? bodyMat : this.materials.glass,
      [0, kind === "danfo" ? 1.72 : 1.48, -0.25],
      [width * 0.88, kind === "danfo" ? 0.65 : 0.7, length * 0.52]);
    this.addBox(root, "Traffic windscreen", this.materials.glass,
      [0, 1.25, length * 0.5 + 0.012], [width * 0.78, 0.48, 0.045]);
    this.addBox(root, "Traffic front bumper", this.materials.dark,
      [0, 0.42, length * 0.5], [width, 0.16, 0.12]);
    this.addBox(root, "Traffic rear bumper", this.materials.dark,
      [0, 0.42, -length * 0.5], [width, 0.16, 0.12]);
    for (const x of [-width * 0.52, width * 0.52]) {
      for (const z of [-length * 0.31, length * 0.31]) {
        const wheel = new pc.Entity("Traffic wheel");
        wheel.addComponent("render", { type: "cylinder", castShadows: false });
        wheel.render.material = this.materials.tyre;
        root.addChild(wheel);
        wheel.setLocalPosition(x, 0.43, z);
        wheel.setLocalScale(0.42, 0.34, 0.42);
        wheel.setLocalEulerAngles(0, 0, 90);
      }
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
