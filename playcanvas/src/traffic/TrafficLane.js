import * as pc from "https://cdn.jsdelivr.net/npm/playcanvas@2.24.2/build/playcanvas.mjs";

/**
 * TrafficLane is a lightweight directed lane segment.
 * Lanes can be connected to form junctions and route branches.
 *
 * Example:
 * const marinaOut = new TrafficLane({
 *   id: "marina-outbound",
 *   points: [new pc.Vec3(0, 0.2, 0), new pc.Vec3(0, 0.2, 80)],
 *   speedLimitKph: 50
 * });
 * const bridge = new TrafficLane({ id: "bridge-east", points: bridgePoints, speedLimitKph: 70 });
 * marinaOut.connect(bridge);
 * const waypoint = marinaOut.getPointAtDistance(18);
 */
export class TrafficLane {
  constructor(options = {}) {
    this.id = options.id || ("lane-" + Math.random().toString(36).slice(2, 9));
    this.points = (options.points || []).map((p) =>
      p instanceof pc.Vec3 ? p.clone() : new pc.Vec3(p.x, p.y, p.z)
    );
    this.speedLimitKph = Math.max(5, options.speedLimitKph || 40);
    this.laneWidth = Math.max(2.4, options.laneWidth || 3.5);
    this.direction = options.direction || "forward";
    this.nextLanes = [];
    this.previousLanes = [];
    this.cumulativeDistances = [];
    this.length = 0;
    this.rebuildDistances();
  }

  rebuildDistances() {
    this.cumulativeDistances.length = 0;
    this.length = 0;
    if (!this.points.length) return;
    this.cumulativeDistances.push(0);
    for (let i = 1; i < this.points.length; i++) {
      this.length += this.points[i].distance(this.points[i - 1]);
      this.cumulativeDistances.push(this.length);
    }
  }

  connect(nextLane) {
    if (!(nextLane instanceof TrafficLane)) {
      throw new TypeError("TrafficLane.connect expects another TrafficLane.");
    }
    if (nextLane === this) throw new Error("A lane cannot connect to itself.");
    if (!this.nextLanes.includes(nextLane)) this.nextLanes.push(nextLane);
    if (!nextLane.previousLanes.includes(this)) nextLane.previousLanes.push(this);
    return this;
  }

  disconnect(nextLane) {
    this.nextLanes = this.nextLanes.filter((lane) => lane !== nextLane);
    nextLane.previousLanes = nextLane.previousLanes.filter((lane) => lane !== this);
    return this;
  }

  getPointAtDistance(distance) {
    if (!this.points.length) return null;
    if (this.points.length === 1 || this.length <= 0) return this.points[0].clone();

    const d = pc.math.clamp(distance, 0, this.length);
    let index = 0;
    while (index < this.cumulativeDistances.length - 2 &&
      this.cumulativeDistances[index + 1] < d) index++;

    const startDistance = this.cumulativeDistances[index];
    const endDistance = this.cumulativeDistances[index + 1];
    const span = Math.max(0.0001, endDistance - startDistance);
    const t = (d - startDistance) / span;
    return this.points[index].clone().lerp(this.points[index + 1], t);
  }

  getDirectionAtDistance(distance) {
    if (this.points.length < 2) return new pc.Vec3(0, 0, 1);
    const d = pc.math.clamp(distance, 0, this.length);
    let index = 0;
    while (index < this.cumulativeDistances.length - 2 &&
      this.cumulativeDistances[index + 1] < d) index++;
    return this.points[index + 1].clone().sub(this.points[index]).normalize();
  }

  getSpeedLimitMetersPerSecond() {
    return this.speedLimitKph / 3.6;
  }

  chooseNextLane(selector = null) {
    if (!this.nextLanes.length) return null;
    if (selector) {
      const selected = selector(this.nextLanes.slice(), this);
      if (selected && this.nextLanes.includes(selected)) return selected;
    }
    return this.nextLanes[0];
  }

  static connectBranch(parentLane, branchLane) {
    parentLane.connect(branchLane);
    return branchLane;
  }
}

/** Registry for named lanes and simple route lookup. */
export class TrafficLaneNetwork {
  constructor() {
    this.lanes = new Map();
  }

  add(lane) {
    if (!(lane instanceof TrafficLane)) throw new TypeError("Expected a TrafficLane.");
    if (this.lanes.has(lane.id)) throw new Error("Duplicate traffic lane id: " + lane.id);
    this.lanes.set(lane.id, lane);
    return lane;
  }

  get(id) {
    return this.lanes.get(id) || null;
  }

  connect(fromId, toId) {
    const from = this.get(fromId);
    const to = this.get(toId);
    if (!from || !to) throw new Error("Cannot connect unknown traffic lanes.");
    from.connect(to);
    return this;
  }

  getRoute(startId, maxHops = 32) {
    const start = this.get(startId);
    if (!start) return [];
    const route = [start];
    const visited = new Set([start.id]);
    let current = start;
    while (current.nextLanes.length && route.length < maxHops) {
      const next = current.nextLanes.find((lane) => !visited.has(lane.id));
      if (!next) break;
      route.push(next);
      visited.add(next.id);
      current = next;
    }
    return route;
  }
}
