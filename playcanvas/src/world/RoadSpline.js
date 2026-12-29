import * as pc from "https://cdn.jsdelivr.net/npm/playcanvas@2.24.2/build/playcanvas.mjs";

/**
 * RoadSpline builds a lightweight segmented road from world-space control points.
 * Local +Z is the forward direction. Banking is applied per segment.
 *
 * Example:
 * const road = new RoadSpline(app, {
 *   name: "Lekki-Ikoyi Link Bridge",
 *   points: [
 *     new pc.Vec3(-8, 0, 0),
 *     new pc.Vec3(-4, 1, 24),
 *     new pc.Vec3(8, 2, 52),
 *     new pc.Vec3(18, 1, 82)
 *   ],
 *   width: 16,
 *   segmentsPerSpan: 12,
 *   bankDegrees: 5,
 *   barriers: true,
 *   collision: true
 * });
 * road.build();
 */
export class RoadSpline {
  constructor(app, options = {}) {
    if (!app) throw new Error("RoadSpline requires a PlayCanvas Application.");
    this.app = app;
    this.options = {
      name: "Road Spline",
      points: [],
      width: 12,
      thickness: 0.35,
      segmentsPerSpan: 10,
      bankDegrees: 0,
      barrierHeight: 1.05,
      barrierThickness: 0.28,
      shoulderWidth: 0.8,
      barriers: true,
      collision: true,
      roadColor: new pc.Color(0.12, 0.14, 0.16),
      barrierColor: new pc.Color(0.42, 0.44, 0.44),
      ...options
    };
    this.root = new pc.Entity(this.options.name);
    this.app.root.addChild(this.root);
    this.materials = this.createMaterials();
    this.samples = [];
    this.built = false;
  }

  createMaterials() {
    const road = new pc.StandardMaterial();
    road.name = this.options.name + " Asphalt";
    road.diffuse.copy(this.options.roadColor);
    road.gloss = 0.12;
    road.update();

    const barrier = new pc.StandardMaterial();
    barrier.name = this.options.name + " Barrier";
    barrier.diffuse.copy(this.options.barrierColor);
    barrier.gloss = 0.2;
    barrier.update();

    return { road, barrier };
  }

  // Catmull-Rom interpolation keeps the bridge curve smooth through its anchors.
  interpolate(p0, p1, p2, p3, t) {
    const t2 = t * t;
    const t3 = t2 * t;
    return new pc.Vec3(
      0.5 * ((2 * p1.x) + (-p0.x + p2.x) * t +
        (2*p0.x - 5*p1.x + 4*p2.x - p3.x) * t2 +
        (-p0.x + 3*p1.x - 3*p2.x + p3.x) * t3),
      0.5 * ((2 * p1.y) + (-p0.y + p2.y) * t +
        (2*p0.y - 5*p1.y + 4*p2.y - p3.y) * t2 +
        (-p0.y + 3*p1.y - 3*p2.y + p3.y) * t3),
      0.5 * ((2 * p1.z) + (-p0.z + p2.z) * t +
        (2*p0.z - 5*p1.z + 4*p2.z - p3.z) * t2 +
        (-p0.z + 3*p1.z - 3*p2.z + p3.z) * t3)
    );
  }

  createSamples() {
    const anchors = this.options.points.map((p) =>
      p instanceof pc.Vec3 ? p.clone() : new pc.Vec3(p.x, p.y, p.z)
    );
    if (anchors.length < 2) {
      throw new Error("RoadSpline needs at least two control points.");
    }

    const samples = [];
    const steps = Math.max(2, this.options.segmentsPerSpan | 0);
    for (let span = 0; span < anchors.length - 1; span++) {
      const p0 = anchors[Math.max(0, span - 1)];
      const p1 = anchors[span];
      const p2 = anchors[span + 1];
      const p3 = anchors[Math.min(anchors.length - 1, span + 2)];
      for (let step = 0; step < steps; step++) {
        samples.push(this.interpolate(p0, p1, p2, p3, step / steps));
      }
    }
    samples.push(anchors[anchors.length - 1]);
    return samples;
  }

  addBox(name, material, position, scale, yaw, bank = 0, collision = false) {
    const entity = new pc.Entity(name);
    entity.addComponent("render", { type: "box" });
    entity.render.material = material;
    this.root.addChild(entity);
    entity.setPosition(position);
    entity.setLocalScale(scale);
    entity.setEulerAngles(0, yaw, bank);

    if (collision && this.options.collision) {
      entity.addComponent("collision", {
        type: "box",
        halfExtents: new pc.Vec3(scale.x * 0.5, scale.y * 0.5, scale.z * 0.5)
      });
      entity.addComponent("rigidbody", { type: "static", friction: 0.9, restitution: 0 });
    }
    return entity;
  }

  build() {
    if (this.built) return this;
    this.samples = this.createSamples();
    const width = Math.max(4, this.options.width);
    const half = width * 0.5;
    const thickness = Math.max(0.12, this.options.thickness);

    for (let i = 0; i < this.samples.length - 1; i++) {
      const a = this.samples[i];
      const b = this.samples[i + 1];
      const delta = b.clone().sub(a);
      const length = delta.length();
      if (length < 0.05) continue;

      const midpoint = a.clone().add(b).mulScalar(0.5);
      const yaw = Math.atan2(delta.x, delta.z) * pc.math.RAD_TO_DEG;
      const bank = this.getBankDegrees(i, this.samples.length);
      const roadCenter = midpoint.clone();
      roadCenter.y -= thickness * 0.5;

      this.addBox(
        "Road deck " + i, this.materials.road, roadCenter,
        new pc.Vec3(width, thickness, length + 0.12),
        yaw, bank, true
      );

      if (this.options.barriers) {
        const barrierOffset = half + this.options.barrierThickness * 0.5;
        for (const side of [-1, 1]) {
          const radians = yaw * pc.math.DEG_TO_RAD;
          const sideX = Math.cos(radians) * side * barrierOffset;
          const sideZ = -Math.sin(radians) * side * barrierOffset;
          const barrierPosition = midpoint.clone().add(new pc.Vec3(sideX, this.options.barrierHeight * 0.5, sideZ));
          this.addBox(
            "Bridge safety barrier " + i + " " + side,
            this.materials.barrier,
            barrierPosition,
            new pc.Vec3(this.options.barrierThickness, this.options.barrierHeight, length + 0.12),
            yaw, bank, true
          );
        }
      }
    }

    this.built = true;
    return this;
  }

  getBankDegrees(index, count) {
    const peak = this.options.bankDegrees;
    if (!peak || count < 3) return 0;
    const t = index / (count - 1);
    // Smoothly ease into and out of the curve's bank.
    return Math.sin(t * Math.PI) * peak;
  }

  getLength() {
    let total = 0;
    for (let i = 1; i < this.samples.length; i++) {
      total += this.samples[i].distance(this.samples[i - 1]);
    }
    return total;
  }

  destroy() {
    this.root.destroy();
    this.samples.length = 0;
    this.built = false;
  }
}
