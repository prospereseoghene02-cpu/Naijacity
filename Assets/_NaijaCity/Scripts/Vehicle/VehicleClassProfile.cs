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
    VIExecutive,
    GidiCruiser,
    IslandRunner,
    DanfoClassic,
    BRTExpress,
    EkoPhantom,
    LekkiV8,
    OkadaSprint
}

[CreateAssetMenu(
    fileName = "NewVehicleProfile",
    menuName = "Naija City/Vehicle Class Profile"
)]
public class VehicleClassProfile : ScriptableObject
{
    [Header("Identity")]
    public string className = "Saloon";
    public string vehicleName = "VI Executive";
    public VehicleModel model = VehicleModel.VIExecutive;
    public VehicleClassType classType = VehicleClassType.Saloon;
    public DrivetrainType drivetrain = DrivetrainType.FWD;

    [Header("Chassis & Weight")]
    [Min(1f)]
    public float mass = 1400f;

    public Vector3 centerOfMassOffset =
        new Vector3(0f, -0.35f, 0f);

    [Header("Suspension")]
    [Min(0f)]
    public float restLength = 0.50f;

    [Min(0.01f)]
    public float wheelRadius = 0.34f;

    [Min(0f)]
    public float springStiffness = 32000f;

    [Min(0f)]
    public float damping = 4200f;

    [Min(0f)]
    public float maxSuspensionForce = 65000f;

    [Header("Tire Grip & Friction")]
    [Range(0.1f, 1.5f)]
    public float frontLateralGrip = 0.88f;

    [Range(0.1f, 1.5f)]
    public float rearLateralGrip = 0.82f;

    [Range(0.05f, 1f)]
    public float handbrakeGrip = 0.25f;

    [Header("Engine & Steering")]
    [Min(0f)]
    public float motorForce = 1800f;

    [Min(0f)]
    public float brakeForce = 3200f;

    [Min(0f)]
    public float reverseForce = 1200f;

    [Range(0f, 60f)]
    public float maxSteerAngle = 32f;

    [Min(0f)]
    public float steerSpeed = 7f;

    [Min(0f)]
    public float maxSpeedKmh = 180f;

    [Header("Stability")]
    [Min(0f)]
    public float antiRollStiffness = 6000f;

    [Min(0f)]
    public float yawAssistDamping = 1.5f;

    public static VehicleClassProfile CreatePreset(VehicleModel presetModel)
    {
        VehicleClassProfile profile =
            CreateInstance<VehicleClassProfile>();

        profile.ApplyModelPreset(presetModel);
        return profile;
    }

    [ContextMenu("Apply Selected Model Preset")]
    public void ApplyCurrentModelPreset()
    {
        ApplyModelPreset(model);
#if UNITY_EDITOR
        UnityEditor.EditorUtility.SetDirty(this);
#endif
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
                steerSpeed = 7f;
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
                yawAssistDamping = 2f;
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
                steerSpeed = 5.5f;
                maxSpeedKmh = 190f;

                antiRollStiffness = 9000f;
                yawAssistDamping = 2.2f;
                break;

            case VehicleModel.DanfoClassic:
                className = "Danfo";
                vehicleName = "Danfo Classic";
                classType = VehicleClassType.Danfo;
                drivetrain = DrivetrainType.RWD;

                mass = 1900f;
                centerOfMassOffset = new Vector3(0f, -0.48f, 0f);
                restLength = 0.40f;
                wheelRadius = 0.36f;
                springStiffness = 58000f;
                damping = 6200f;
                maxSuspensionForce = 105000f;

                frontLateralGrip = 0.90f;
                rearLateralGrip = 0.85f;
                handbrakeGrip = 0.35f;

                motorForce = 3000f;
                brakeForce = 6000f;
                reverseForce = 1300f;
                maxSteerAngle = 36f;
                steerSpeed = 6f;
                maxSpeedKmh = 140f;

                antiRollStiffness = 11000f;
                yawAssistDamping = 3.5f;
                break;

            case VehicleModel.BRTExpress:
                className = "Bus";
                vehicleName = "BRT Express";
                classType = VehicleClassType.Bus;
                drivetrain = DrivetrainType.RWD;

                mass = 8500f;
                centerOfMassOffset = new Vector3(0f, -0.75f, 0f);
                restLength = 0.48f;
                wheelRadius = 0.48f;
                springStiffness = 150000f;
                damping = 15000f;
                maxSuspensionForce = 260000f;

                frontLateralGrip = 0.85f;
                rearLateralGrip = 0.80f;
                handbrakeGrip = 0.45f;

                motorForce = 11000f;
                brakeForce = 18000f;
                reverseForce = 4000f;
                maxSteerAngle = 28f;
                steerSpeed = 4f;
                maxSpeedKmh = 100f;

                antiRollStiffness = 35000f;
                yawAssistDamping = 6f;
                break;

            case VehicleModel.EkoPhantom:
                className = "Supercar";
                vehicleName = "Eko Phantom";
                classType = VehicleClassType.Supercar;
                drivetrain = DrivetrainType.AWD;

                mass = 1550f;
                centerOfMassOffset = new Vector3(0f, -0.42f, 0f);
                restLength = 0.38f;
                wheelRadius = 0.35f;
                springStiffness = 48000f;
                damping = 5200f;
                maxSuspensionForce = 90000f;

                frontLateralGrip = 1.05f;
                rearLateralGrip = 0.95f;
                handbrakeGrip = 0.30f;

                motorForce = 3600f;
                brakeForce = 5200f;
                reverseForce = 1600f;
                maxSteerAngle = 34f;
                steerSpeed = 8f;
                maxSpeedKmh = 260f;

                antiRollStiffness = 9500f;
                yawAssistDamping = 2.4f;
                break;

            case VehicleModel.LekkiV8:
                className = "Supercar";
                vehicleName = "Lekki V8";
                classType = VehicleClassType.Supercar;
                drivetrain = DrivetrainType.AWD;

                mass = 1650f;
                centerOfMassOffset = new Vector3(0f, -0.48f, 0f);
                restLength = 0.32f;
                wheelRadius = 0.36f;
                springStiffness = 62000f;
                damping = 6500f;
                maxSuspensionForce = 110000f;

                frontLateralGrip = 1.25f;
                rearLateralGrip = 1.20f;
                handbrakeGrip = 0.22f;

                motorForce = 5200f;
                brakeForce = 7500f;
                reverseForce = 1800f;
                maxSteerAngle = 30f;
                steerSpeed = 9f;
                maxSpeedKmh = 330f;

                antiRollStiffness = 14000f;
                yawAssistDamping = 3.2f;
                break;

            case VehicleModel.OkadaSprint:
                className = "Motorcycle";
                vehicleName = "Okada Sprint";
                classType = VehicleClassType.Motorcycle;
                drivetrain = DrivetrainType.RWD;

                mass = 180f;
                centerOfMassOffset = new Vector3(0f, -0.18f, 0f);
                restLength = 0.22f;
                wheelRadius = 0.28f;
                springStiffness = 14000f;
                damping = 1600f;
                maxSuspensionForce = 24000f;

                frontLateralGrip = 0.95f;
                rearLateralGrip = 0.90f;
                handbrakeGrip = 0.40f;

                motorForce = 900f;
                brakeForce = 1400f;
                reverseForce = 0f;
                maxSteerAngle = 38f;
                steerSpeed = 10f;
                maxSpeedKmh = 120f;

                antiRollStiffness = 0f;
                yawAssistDamping = 1.2f;
                break;

            default:
                Debug.LogWarning(
                    "No vehicle preset exists for model: " + targetModel,
                    this
                );
                break;
        }

#if UNITY_EDITOR
        UnityEditor.EditorUtility.SetDirty(this);
#endif
    }
}
