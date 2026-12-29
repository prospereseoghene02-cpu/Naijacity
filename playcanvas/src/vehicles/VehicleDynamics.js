/**
 * Original Naija City arcade/road vehicle dynamics.
 * Tuned for responsive touch play: progressive throttle, braking before
 * reverse, speed-sensitive steering, and rolling resistance.
 * This is kinematic handling, not a tyre/suspension physics simulation.
 */
export const GIDI_CRUISER_PROFILE = Object.freeze({
  maxForwardSpeed: 29,
  maxReverseSpeed: 8,
  acceleration: 10.5,
  serviceBrake: 23,
  reverseAcceleration: 5.2,
  rollingResistance: 0.72,
  steeringAtLowSpeed: 0.72,
  steeringAtHighSpeed: 0.34,
  steeringResponse: 2.8,
  lateralGrip: 0.9
});

const clamp = (value, min, max) => Math.max(min, Math.min(max, value));
const approach = (value, target, amount) =>
  value + (target - value) * clamp(amount, 0, 1);

/**
 * Mutates and returns { speed, yaw }.
 * input: { throttle: -1..1, steer: -1..1 }
 */
export function stepVehicleDynamics(state, input, dt, profile = GIDI_CRUISER_PROFILE) {
  const step = clamp(dt, 0, 0.05);
  const throttle = clamp(input.throttle || 0, -1, 1);
  const steer = clamp(input.steer || 0, -1, 1);
  let speed = state.speed || 0;
  let yaw = state.yaw || 0;

  if (throttle > 0) {
    if (speed < -0.25) speed = approach(speed, 0, profile.serviceBrake * step / Math.max(1, Math.abs(speed)));
    else speed += profile.acceleration * throttle * step;
  } else if (throttle < 0) {
    if (speed > 0.35) speed = Math.max(0, speed - profile.serviceBrake * Math.abs(throttle) * step);
    else speed -= profile.reverseAcceleration * Math.abs(throttle) * step;
  } else {
    speed = approach(speed, 0, profile.rollingResistance * step);
  }

  speed = clamp(speed, -profile.maxReverseSpeed, profile.maxForwardSpeed);
  const speedRatio = clamp(Math.abs(speed) / profile.maxForwardSpeed, 0, 1);
  const steeringAuthority = profile.steeringAtLowSpeed +
    (profile.steeringAtHighSpeed - profile.steeringAtLowSpeed) * speedRatio;
  const direction = speed < -0.15 ? -1 : 1;
  yaw += steer * steeringAuthority * direction * step;
  // At speed, tyres resist instantaneous sideways changes rather than pivoting.
  if (Math.abs(speed) > 2) yaw = approach(yaw, yaw + steer * profile.lateralGrip * step * 0.18, profile.steeringResponse * step);

  state.speed = speed;
  state.yaw = yaw;
  return state;
}
