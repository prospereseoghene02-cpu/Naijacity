export function getMobileQualityProfile() {
  const params = new URLSearchParams(window.location.search);
  const requested = params.get("quality");
  const memory = Number(navigator.deviceMemory || 0);
  const cores = Number(navigator.hardwareConcurrency || 0);

  const profiles = {
    high: {
      name: "HIGH",
      maxPixelRatio: 2,
      maxVehicles: 18,
      fogEnd: 620,
      farClip: 560
    },
    balanced: {
      name: "BALANCED",
      maxPixelRatio: 1.5,
      maxVehicles: 14,
      fogEnd: 480,
      farClip: 460
    },
    compatibility: {
      name: "COMPATIBILITY",
      maxPixelRatio: 1,
      maxVehicles: 9,
      fogEnd: 340,
      farClip: 340
    }
  };

  let selected = requested && profiles[requested] ? requested : "balanced";
  if (!requested) {
    if ((memory > 0 && memory <= 4) || (cores > 0 && cores <= 4)) {
      selected = "compatibility";
    } else if (memory >= 8 && cores >= 8) {
      selected = "high";
    }
  }

  return { ...profiles[selected], selected, requested: Boolean(requested) };
}
