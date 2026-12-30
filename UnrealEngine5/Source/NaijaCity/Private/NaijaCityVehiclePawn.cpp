#include "NaijaCityVehiclePawn.h"

#include "Camera/CameraComponent.h"
#include "Components/StaticMeshComponent.h"
#include "GameFramework/SpringArmComponent.h"
#include "Components/InputComponent.h"
#include "Engine/World.h"

ANaijaCityVehiclePawn::ANaijaCityVehiclePawn()
{
    PrimaryActorTick.bCanEverTick = true;
    AutoPossessPlayer = EAutoReceiveInput::Disabled;

    VehicleBody = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("VehicleBody"));
    SetRootComponent(VehicleBody);
    VehicleBody->SetSimulatePhysics(true);
    VehicleBody->SetEnableGravity(true);
    VehicleBody->SetLinearDamping(0.08f);
    VehicleBody->SetAngularDamping(1.8f);
    VehicleBody->SetMassOverrideInKg(NAME_None, 1400.0f, true);
    VehicleBody->SetCollisionProfileName(TEXT("PhysicsActor"));

    ChaseCameraArm = CreateDefaultSubobject<USpringArmComponent>(TEXT("ChaseCameraArm"));
    ChaseCameraArm->SetupAttachment(VehicleBody);
    ChaseCameraArm->TargetArmLength = 650.0f;
    ChaseCameraArm->SetRelativeLocation(FVector(0.0f, 0.0f, 140.0f));
    ChaseCameraArm->SetRelativeRotation(FRotator(-10.0f, 0.0f, 0.0f));
    ChaseCameraArm->bUsePawnControlRotation = false;
    ChaseCameraArm->bEnableCameraLag = true;
    ChaseCameraArm->CameraLagSpeed = 7.0f;

    ChaseCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("ChaseCamera"));
    ChaseCamera->SetupAttachment(ChaseCameraArm, USpringArmComponent::SocketName);

    CockpitCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("CockpitCamera"));
    CockpitCamera->SetupAttachment(VehicleBody);
    CockpitCamera->SetRelativeLocation(FVector(95.0f, 0.0f, 125.0f));
    CockpitCamera->SetRelativeRotation(FRotator(0.0f, 0.0f, 0.0f));
}

void ANaijaCityVehiclePawn::BeginPlay()
{
    Super::BeginPlay();
    DefaultLinearDamping = VehicleBody->GetLinearDamping();
    bUsingChaseCamera = bStartInChaseCamera;
    UpdateCameraMode();
}

void ANaijaCityVehiclePawn::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
    Super::SetupPlayerInputComponent(PlayerInputComponent);
    check(PlayerInputComponent);

    PlayerInputComponent->BindAxis(TEXT("VehicleThrottle"), this, &ANaijaCityVehiclePawn::SetThrottle);
    PlayerInputComponent->BindAxis(TEXT("VehicleSteer"), this, &ANaijaCityVehiclePawn::SetSteering);
    PlayerInputComponent->BindAxis(TEXT("VehicleBrake"), this, &ANaijaCityVehiclePawn::SetBrake);
    PlayerInputComponent->BindAction(TEXT("VehicleToggleCamera"), IE_Pressed, this, &ANaijaCityVehiclePawn::ToggleCamera);
}

void ANaijaCityVehiclePawn::SetThrottle(float Value)
{
    ThrottleInput = FMath::Clamp(Value, -1.0f, 1.0f);
}

void ANaijaCityVehiclePawn::SetSteering(float Value)
{
    SteeringInput = FMath::Clamp(Value, -1.0f, 1.0f);
}

void ANaijaCityVehiclePawn::SetBrake(float Value)
{
    BrakeInput = FMath::Clamp(Value, 0.0f, 1.0f);
}

void ANaijaCityVehiclePawn::ToggleCamera()
{
    bUsingChaseCamera = !bUsingChaseCamera;
    UpdateCameraMode();
}

void ANaijaCityVehiclePawn::UpdateCameraMode()
{
    if (ChaseCamera)
    {
        ChaseCamera->SetActive(bUsingChaseCamera);
    }
    if (CockpitCamera)
    {
        CockpitCamera->SetActive(!bUsingChaseCamera);
    }
}

void ANaijaCityVehiclePawn::ApplyVehicleInput(float DeltaSeconds)
{
    if (!VehicleBody || !VehicleBody->IsSimulatingPhysics())
    {
        return;
    }

    const FVector Velocity = VehicleBody->GetPhysicsLinearVelocity();
    const float SpeedKmh = Velocity.Size() * 0.036f;

    if (BrakeInput > KINDA_SMALL_NUMBER)
    {
        VehicleBody->SetLinearDamping(DefaultLinearDamping + BrakeStrength * BrakeInput);
    }
    else
    {
        VehicleBody->SetLinearDamping(DefaultLinearDamping);
    }

    if (SpeedKmh < MaximumSpeedKmh || ThrottleInput < 0.0f)
    {
        VehicleBody->AddForce(GetActorForwardVector() * DriveForce * ThrottleInput);
    }

    if (Velocity.SizeSquared() > 250000.0f && FMath::Abs(SteeringInput) > KINDA_SMALL_NUMBER)
    {
        const float SpeedFactor = FMath::Clamp(Velocity.Size() / 1800.0f, 0.2f, 1.0f);
        VehicleBody->AddTorqueInRadians(
            FVector::UpVector * SteeringTorque * SteeringInput * SpeedFactor,
            NAME_None, true);
    }
}

void ANaijaCityVehiclePawn::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    ApplyVehicleInput(DeltaSeconds);
}
