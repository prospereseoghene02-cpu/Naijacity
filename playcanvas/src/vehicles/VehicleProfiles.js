/**
 * Naija City original vehicle engineering catalogue.
 * Values are first-pass gameplay targets, not real-world homologation data.
 * Dimensions are metres; mass is kilograms; speeds are metres per second.
 */
const shared = {
  rollingResistance: 0.72,
  steeringResponse: 2.8
};

export const VEHICLE_PROFILES = Object.freeze({
  gidiCruiser: Object.freeze({
    id: "gidi-cruiser",
    displayName: "Gidi Cruiser",
    class: "luxury-suv",
    drivetrain: "awd",
    dimensions: { length: 4.85, width: 1.98, height: 1.82, wheelbase: 2.90 },
    massKg: 2480,
    engine: { powerKw: 330, torqueNm: 650 },
    maxForwardSpeed: 29,
    maxReverseSpeed: 8,
    acceleration: 10.5,
    serviceBrake: 23,
    reverseAcceleration: 5.2,
    steeringAtLowSpeed: 0.72,
    steeringAtHighSpeed: 0.34,
    lateralGrip: 0.9,
    suspension: { frontSpring: 34000, rearSpring: 37000, damping: 4200, travel: 0.22 },
    tyre: { frontGrip: 0.9, rearGrip: 0.92 }
  }),
  lagosDanfo: Object.freeze({
    id: "lagos-danfo",
    displayName: "Lagos Danfo",
    class: "commercial-minibus",
    drivetrain: "rwd",
    dimensions: { length: 5.15, width: 2.02, height: 2.45, wheelbase: 3.05 },
    massKg: 3150,
    engine: { powerKw: 105, torqueNm: 320 },
    maxForwardSpeed: 22,
    maxReverseSpeed: 5,
    acceleration: 5.2,
    serviceBrake: 15,
    reverseAcceleration: 3.0,
    steeringAtLowSpeed: 0.54,
    steeringAtHighSpeed: 0.22,
    steeringResponse: 2.1,
    rollingResistance: 0.9,
    lateralGrip: 0.58,
    suspension: { frontSpring: 26000, rearSpring: 31000, damping: 3600, travel: 0.19 },
    tyre: { frontGrip: 0.62, rearGrip: 0.58 }
  }),
  islandExecutive: Object.freeze({
    id: "island-executive",
    displayName: "Island Executive",
    class: "luxury-sedan",
    drivetrain: "rwd",
    dimensions: { length: 5.25, width: 1.95, height: 1.50, wheelbase: 3.20 },
    massKg: 2240,
    engine: { powerKw: 390, torqueNm: 720 },
    maxForwardSpeed: 31,
    maxReverseSpeed: 8,
    acceleration: 9.2,
    serviceBrake: 24,
    reverseAcceleration: 4.8,
    steeringAtLowSpeed: 0.68,
    steeringAtHighSpeed: 0.31,
    lateralGrip: 0.86,
    suspension: { frontSpring: 30000, rearSpring: 32000, damping: 3900, travel: 0.16 },
    tyre: { frontGrip: 0.86, rearGrip: 0.88 }
  }),
  mainlandSport: Object.freeze({
    id: "mainland-sport",
    displayName: "Mainland Sport",
    class: "sports-coupe",
    drivetrain: "rwd",
    dimensions: { length: 4.55, width: 1.92, height: 1.31, wheelbase: 2.72 },
    massKg: 1580,
    engine: { powerKw: 410, torqueNm: 560 },
    maxForwardSpeed: 36,
    maxReverseSpeed: 9,
    acceleration: 13.5,
    serviceBrake: 29,
    reverseAcceleration: 5.8,
    steeringAtLowSpeed: 0.78,
    steeringAtHighSpeed: 0.39,
    lateralGrip: 1.12,
    suspension: { frontSpring: 42000, rearSpring: 44000, damping: 4700, travel: 0.11 },
    tyre: { frontGrip: 1.08, rearGrip: 1.12 }
  }),
  islandHauler: Object.freeze({
    id: "island-hauler",
    displayName: "Island Hauler",
    class: "heavy-truck",
    drivetrain: "rwd",
    dimensions: { length: 8.2, width: 2.5, height: 3.35, wheelbase: 4.65 },
    massKg: 8200,
    engine: { powerKw: 235, torqueNm: 950 },
    maxForwardSpeed: 19,
    maxReverseSpeed: 4,
    acceleration: 3.6,
    serviceBrake: 12,
    reverseAcceleration: 2.2,
    steeringAtLowSpeed: 0.42,
    steeringAtHighSpeed: 0.16,
    steeringResponse: 1.7,
    rollingResistance: 1.05,
    lateralGrip: 0.42,
    suspension: { frontSpring: 62000, rearSpring: 85000, damping: 7600, travel: 0.24 },
    tyre: { frontGrip: 0.5, rearGrip: 0.46 }
  })
});

export const GIDI_CRUISER_PROFILE = Object.freeze({
  ...shared,
  ...VEHICLE_PROFILES.gidiCruiser
});
