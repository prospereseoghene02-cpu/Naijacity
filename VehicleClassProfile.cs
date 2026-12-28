using UnityEngine;

public enum VehicleClassType
{
    Saloon,
    SUV,
    Danfo,
    Bus,
    SportsCar,
    Supercar,
    Motorcycle
}

public enum DrivetrainType
{
    FWD,
    RWD,
    AWD
}

public enum VehicleModel
{
    VIExecutive,    // Saloon
    GidiCruiser,    // Luxury SUV
    IslandRunner,   // Heavy Armored SUV
    DanfoClassic,   // Iconic Lagos Yellow Minibus
    BRTExpress,     // High-Capacity City Bus
    EkoPhantom,     // Wide-Body Sports Coupe
    LekkiV8,        // Exotic Supercar
    OkadaSprint     // Street Motorcycle
}

[CreateAssetMenu(fileName = "NewVehicleProfile", menuName = "Naija City/Vehicle Class Profile")]
public class VehicleClassProfile : ScriptableObject
{
    [Header("Identity")]
    public string className = "Saloon";
    public string vehicleName = "VI Executive";
    public VehicleModel model = VehicleModel.VIExecutive;
    public VehicleClassType classType = VehicleClassType.Saloon;
    public DrivetrainType drivetrain = DrivetrainType.FWD;

    [Header("Chassis & Weight")]
    public float mass = 1400f;
    public Vector3 centerOfMassOffset = new Vector3(0f, -0.35f, 0f);

    [Header("Suspension")]
    public float restLength = 0.50f;
    public float wheelRadius = 0.34f;
    public float springStiffness = 32000f;
    public float damping = 4200f;
    public float maxSuspensionForce = 65000f;

    [Header("Tire Grip & Friction")]
    [Range(0.1f, 1.5f)] public float frontLateralGrip = 0.88f;
    [Range(0.1f, 1.5f)] public float rearLateralGrip = 0.82f;
    [Range(0.05f, 1.0f)] public float handbrakeGrip = 0.25f;

    [Header("Engine & Steering")]
    public float motorForce = 1800f;
    public float brakeForce = 3200f;
    public float reverseForce = 1200f;
    public float maxSteerAngle = 32f;
    public float steerSpeed = 7f;
    public float maxSpeedKmh = 180f;

    [Header("Stability")]
    public float antiRollStiffness = 6000f;
    public float yawAssistDamping = 1.5f;

    /// <summary>
    /// Creates a ready-to-use runtime profile for any Naija City vehicle model.
    /// </summary>
    public static VehicleClassProfile CreatePreset(VehicleModel presetModel)
    {
        var p = CreateInstance<VehicleClassProfile>();
        p.ApplyModelPreset(presetModel);
        return p;
    }

    [ContextMenu("Apply Selected Model Preset")]
    public void ApplyCurrentModelPreset()
    {
        ApplyModelPreset(model);
    }

    public void ApplyModelPreset(VehicleModel targetModel)
    {
        model = targetModel;

        switch (targetModel)
        {
            case VehicleModel.VIExecutive:
                className = "Saloon";
                vehicleName = "VI Executive";
                classType = VehicleClassType.Saloon;
                drivetrain = DrivetrainType.FWD;
                mass = 1400f;
                centerOfMassOffset = new Vector3(0f, -0.35f, 0f);
                restLength = 0.48f;
                wheelRadius = 0.34f;
                springStiffness = 32000f;
                damping = 4200f;
                maxSuspensionForce = 65000f;
                frontLateralGrip = 0.88f;
                rearLateralGrip = 0.82f;
                handbrakeGrip = 0.25f;
                motorForce = 1800f;
                brakeForce = 3200f;
                reverseForce = 1200f;
                maxSteerAngle = 32f;
                steerSpeed = 7.0f;
                maxSpeedKmh = 180f;
                antiRollStiffness = 6000f;
                yawAssistDamping = 1.5f;
                break;

            case VehicleModel.GidiCruiser:
                className = "SUV";
                vehicleName = "Gidi Cruiser";
                classType = VehicleClassType.SUV;
                drivetrain = DrivetrainType.AWD;
                mass = 2300f;
                centerOfMassOffset = new Vector3(0f, -0.42f, 0f);
                restLength = 0.60f;
                wheelRadius = 0.42f;
                springStiffness = 46000f;
                damping = 5600f;
                maxSuspensionForce = 100000f;
                frontLateralGrip = 0.78f;
                rearLateralGrip = 0.78f;
                handbrakeGrip = 0.38f;
                motorForce = 2900f;
                brakeForce = 4800f;
                reverseForce = 1800f;
                maxSteerAngle = 30f;
                steerSpeed = 5.5f;
                maxSpeedKmh = 190f;
                antiRollStiffness = 7500f;
                yawAssistDamping = 2.0f;
                break;

            case VehicleModel.IslandRunner:
                className = "SUV";
                vehicleName = "Island Runner";
                classType = VehicleClassType.SUV;
                drivetrain = DrivetrainType.AWD;
                mass = 2850f;
                centerOfMassOffset = new Vector3(0f, -0.46f, 0f);
                restLength = 0.58f;
                wheelRadius = 0.43f;
                springStiffness = 56000f;
                damping = 6800f;
                maxSuspensionForce = 120000f;
                frontLateralGrip = 0.80f;
                rearLateralGrip = 0.80f;
                handbrakeGrip = 0.40f;
                motorForce = 3300f;
                brakeForce = 6200f;
                reverseForce = 2000f;
                maxSteerAngle = 29f;
                steerSpeed = 5.0f;
                maxSpeedKmh = 175f;
                antiRollStiffness = 8800f;
                yawAssistDamping = 2.2f;
                break;

            case VehicleModel.DanfoClassic:
                className = "Danfo";
                vehicleName = "Danfo Classic";
                classType = VehicleClassType.Danfo;
                drivetrain = DrivetrainType.RWD;
                mass = 2100f;
                centerOfMassOffset = new Vector3(0f, -0.30f, 0f);
                restLength = 0.55f;
                wheelRadius = 0.35f;
                springStiffness = 38000f;
                damping = 4400f;
                maxSuspensionForce = 85000f;
                frontLateralGrip = 0.72f;
                rearLateralGrip = 0.68f;
                handbrakeGrip = 0.32f;
                motorForce = 2100f;
                brakeForce = 3600f;
                reverseForce = 1300f;
                maxSteerAngle = 35f;
                steerSpeed = 5.2f;
                maxSpeedKmh = 125f;
                antiRollStiffness = 4800f;
                yawAssistDamping = 1.8f;
                break;

            case VehicleModel.BRTExpress:
                className = "Bus";
                vehicleName = "BRT Express";
                classType = VehicleClassType.Bus;
                drivetrain = DrivetrainType.RWD;
                mass = 9500f;
                centerOfMassOffset = new Vector3(0f, -0.55f, 0f);
                restLength = 0.52f;
                wheelRadius = 0.50f;
                springStiffness = 140000f;
                damping = 16000f;
                maxSuspensionForce = 320000f;
                frontLateralGrip = 0.70f;
                rearLateralGrip = 0.68f;
                handbrakeGrip = 0.45f;
                motorForce = 7500f;
                brakeForce = 14000f;
                reverseForce = 4200f;
                maxSteerAngle = 26f;
                steerSpeed = 3.5f;
                maxSpeedKmh = 105f;
                antiRollStiffness = 18000f;
                yawAssistDamping = 3.0f;
                break;

            case VehicleModel.EkoPhantom:
                className = "Sports Car";
                vehicleName = "Eko Phantom";
                classType = VehicleClassType.SportsCar;
                drivetrain = DrivetrainType.RWD;
                mass = 1550f;
                centerOfMassOffset = new Vector3(0f, -0.42f, 0f);
                restLength = 0.38f;
                wheelRadius = 0.35f;
                springStiffness = 48000f;
                damping
