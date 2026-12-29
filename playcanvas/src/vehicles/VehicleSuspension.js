/**
 * Per-wheel spring/damper travel solver for Naija City.
 *
 * This integrates a damped suspension response for each wheel using the
 * profile's axle spring rate, damping and quarter-vehicle sprung mass.
 * The chassis remains kinematic in this prototype: spring forces are used
 * to resolve wheel travel only, not to move a rigidbody chassis.
 */
const clamp = (value, min, max) => Math.max(min, Math.min(max, value));

export function stepWheelSuspension(wheelState, cornerHeight, chassisHeight, dt, profile, frontAxle = false) {
  const suspension = profile.suspension || {};
  const travel = Math.max(0.01, suspension.travel ?? 0.18);
  const targetOffset = clamp(cornerHeight - chassisHeight, -travel, travel);
  const springRate = frontAxle
    ? (suspension.frontSpring ?? 30000)
    : (suspension.rearSpring ?? 32000);
  const damping = suspension.damping ?? 3800;
  const sprungMass = Math.max(1, (profile.massKg ?? 1800) / 4);
  const step = clamp(dt, 0, 0.05);

  // Substeps keep the spring/damper integration stable on mobile frame spikes.
  const substeps = Math.max(1, Math.ceil(step / (1 / 120)));
  const h = substeps ? step / substeps : 0;
  for (let i = 0; i < substeps; i++) {
    const displacement = targetOffset - wheelState.offset;
    const springForce = springRate * displacement;
    const damperForce = -damping * (wheelState.velocity || 0);
    const acceleration = (springForce + damperForce) / sprungMass;
    wheelState.velocity = (wheelState.velocity || 0) + acceleration * h;
    wheelState.offset += wheelState.velocity * h;

    if (wheelState.offset > travel) {
      wheelState.offset = travel;
      wheelState.velocity = Math.min(0, wheelState.velocity);
    } else if (wheelState.offset < -travel) {
      wheelState.offset = -travel;
      wheelState.velocity = Math.max(0, wheelState.velocity);
    }
  }
  return wheelState.offset;
}
