/**
 * Lightweight wheel-travel solver for Naija City's first suspension pass.
 * Samples the road height at each wheel and moves the wheel relative to the
 * chassis. This is visual wheel travel, not a force-based rigidbody solver.
 */

const clamp = (value, min, max) => Math.max(min, Math.min(max, value));

export function stepWheelSuspension(wheelState, cornerHeight, chassisHeight, dt, profile) {
  const travel = profile.suspension?.travel ?? 0.18;
  const targetOffset = clamp(cornerHeight - chassisHeight, -travel, travel);
  const response = Math.min(1, Math.max(0, dt) * 12);
  wheelState.offset += (targetOffset - wheelState.offset) * response;
  return wheelState.offset;
}
