#include "NaijaCityVehiclePawn.h"

#include "Camera/CameraComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Components/PointLightComponent.h"
#include "GameFramework/SpringArmComponent.h"
#include "Components/InputComponent.h"
#include "Engine/World.h"
#include "Engine/EngineTypes.h"
#include "NaijaCityPlayerCharacter.h"
#include "GameFramework/Controller.h"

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

    HeadlightLeft = CreateDefaultSubobject<UPointLightComponent>(TEXT("HeadlightLeft"));
    HeadlightLeft->SetupAttachment(VehicleBody);
    HeadlightLeft->SetRelativeLocation(FVector(190.0f, -65.0f, 45.0f));
    HeadlightLeft->SetIntensity(0.0f);
    HeadlightLeft->SetAttenuationRadius(1800.0f);

    HeadlightRight = CreateDefaultSubobject<UPointLightComponent>(TEXT("HeadlightRight"));
    HeadlightRight->SetupAttachment(VehicleBody);
    HeadlightRight->SetRelativeLocation(FVector(190.0f, 65.0f, 45.0f));
    HeadlightRight->SetIntensity(0.0f);
    HeadlightRight->SetAttenuationRadius(1800.0f);

    WheelSetups.SetNum(4);
    WheelSetups[0].LocalPosition = FVector(125.0f, -78.0f, -20.0f);
    WheelSetups[1].LocalPosition = FVector(125.0f, 78.0f, -20.0f);
    WheelSetups[2].LocalPosition = FVector(-125.0f, -78.0f, -20.0f);
    WheelSetups[3].LocalPosition = FVector(-125.0f, 78.0f, -20.0f);
    WheelSetups[0].bSteer = true;
    WheelSetups[1].bSteer = true;
}

void ANaijaCityVehiclePawn::BeginPlay()
{
    Super::BeginPlay();
    DefaultLinearDamping = VehicleBody->GetLinearDamping();
    bUsingChaseCamera = bStartInChaseCamera;
    UpdateCameraMode();

    ClosedDoorTransforms.Reset();
    for (const TObjectPtr<USceneComponent>& Door : DoorPivots)
    {
        ClosedDoorTransforms.Add(IsValid(Door) ? Door->GetRelativeTransform() : FTransform::Identity);
    }

    WheelRestRotations.Reset();
    for (const TObjectPtr<UStaticMeshComponent>& WheelMesh : WheelVisuals)
    {
        WheelRestRotations.Add(IsValid(WheelMesh) ? WheelMesh->GetRelativeRotation() : FRotator::ZeroRotator);
    }

    ClosedWindowLocations.Reset();
    for (const TObjectPtr<USceneComponent>& Window : WindowPanels)
    {
        ClosedWindowLocations.Add(IsValid(Window) ? Window->GetRelativeLocation() : FVector::ZeroVector);
    }
}

void ANaijaCityVehiclePawn::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
    Super::SetupPlayerInputComponent(PlayerInputComponent);
    check(PlayerInputComponent);
    PlayerInputComponent->BindAxis(TEXT("VehicleThrottle"), this, &ANaijaCityVehiclePawn::SetThrottle);
    PlayerInputComponent->BindAxis(TEXT("VehicleSteer"), this, &ANaijaCityVehiclePawn::SetSteering);
    PlayerInputComponent->BindAxis(TEXT("VehicleBrake"), this, &ANaijaCityVehiclePawn::SetBrake);
    PlayerInputComponent->BindAction(TEXT("VehicleToggleCamera"), IE_Pressed, this, &ANaijaCityVehiclePawn::ToggleCamera);
    PlayerInputComponent->BindAction(TEXT("VehicleExit"), IE_Pressed, this, &ANaijaCityVehiclePawn::ExitVehicle);
    PlayerInputComponent->BindAction(TEXT("VehicleHeadlights"), IE_Pressed, this, &ANaijaCityVehiclePawn::ToggleHeadlights);
}

void ANaijaCityVehiclePawn::SetThrottle(float Value) { ThrottleInput = FMath::Clamp(Value, -1.0f, 1.0f); }
void ANaijaCityVehiclePawn::SetSteering(float Value) { SteeringInput = FMath::Clamp(Value, -1.0f, 1.0f); }
void ANaijaCityVehiclePawn::SetBrake(float Value) { BrakeInput = FMath::Clamp(Value, 0.0f, 1.0f); }
void ANaijaCityVehiclePawn::SetMobileThrottle(float Value) { SetThrottle(Value); }
void ANaijaCityVehiclePawn::SetMobileSteering(float Value) { SetSteering(Value); }
void ANaijaCityVehiclePawn::SetMobileBrake(float Value) { SetBrake(Value); }

float ANaijaCityVehiclePawn::GetSpeedKmh() const
{
    return VehicleBody ? VehicleBody->GetPhysicsLinearVelocity().Size() * 0.036f : 0.0f;
}

void ANaijaCityVehiclePawn::ToggleCamera()
{
    bUsingChaseCamera = !bUsingChaseCamera;
    UpdateCameraMode();
}

void ANaijaCityVehiclePawn::UpdateCameraMode()
{
    if (ChaseCamera) ChaseCamera->SetActive(bUsingChaseCamera);
    if (CockpitCamera) CockpitCamera->SetActive(!bUsingChaseCamera);
}

void ANaijaCityVehiclePawn::ApplySuspensionAndTyreForces(float DeltaSeconds)
{
    if (!VehicleBody || !VehicleBody->IsSimulatingPhysics() || !GetWorld()) return;

    const FVector Up = GetActorUpVector();
    const FVector Forward = GetActorForwardVector();
    const FVector Right = GetActorRightVector();

    for (const FNaijaCityWheelSetup& Wheel : WheelSetups)
    {
        const FVector WheelAnchor = GetActorTransform().TransformPosition(Wheel.LocalPosition);
        const float TraceLength = Wheel.SuspensionRestLength + Wheel.Radius;
        FHitResult Hit;
        FCollisionQueryParams Params(SCENE_QUERY_STAT(NaijaCityWheelTrace), false, this);
        const bool bGrounded = GetWorld()->LineTraceSingleByChannel(
            Hit, WheelAnchor, WheelAnchor - Up * TraceLength, ECC_Visibility, Params);

        if (!bGrounded) continue;

        const float CurrentLength = FMath::Clamp(Hit.Distance - Wheel.Radius, 0.0f, Wheel.SuspensionRestLength);
        const float Compression = Wheel.SuspensionRestLength - CurrentLength;
        const FVector PointVelocity = VehicleBody->GetPhysicsLinearVelocityAtPoint(Hit.ImpactPoint);
        const float SuspensionVelocity = FVector::DotProduct(PointVelocity, Up);
        const float SpringForce = Compression * Wheel.SpringStrength - SuspensionVelocity * Wheel.DamperStrength;
        const float ClampedSpringForce = FMath::Clamp(SpringForce, 0.0f, MaximumSuspensionForce);
        VehicleBody->AddForceAtLocation(Up * ClampedSpringForce, Hit.ImpactPoint);

        FVector Longitudinal = Forward;
        if (Wheel.bSteer)
        {
            Longitudinal = FRotationMatrix(FRotator(0.0f, SteeringInput * 32.0f, 0.0f)).TransformVector(Forward);
        }

        const FVector Lateral = FVector::CrossProduct(Hit.ImpactNormal, Longitudinal).GetSafeNormal();
        const float LongSpeed = FVector::DotProduct(PointVelocity, Longitudinal);
        const float SideSpeed = FVector::DotProduct(PointVelocity, Lateral);
        const float GearMultiplier = CurrentGear == 4.0f ? 0.62f :
            (CurrentGear == 3.0f ? 0.78f : (CurrentGear == 2.0f ? 0.9f : 1.0f));
        const float EngineHealthFactor = FMath::Clamp(EngineCondition / 100.0f, 0.15f, 1.0f);
        const float Drive = Wheel.bDrive ? ThrottleInput * DriveForce * 0.25f * GearMultiplier * EngineHealthFactor : 0.0f;
        const float Brake = Wheel.bBrake ? BrakeInput * BrakeStrength * 35000.0f : 0.0f;
        const float LongForce = Drive - FMath::Sign(LongSpeed) * Brake;
        const float TyreHealthFactor = FMath::Clamp(TyreCondition / 100.0f, 0.2f, 1.0f);
        const float SideForce = -SideSpeed * VehicleBody->GetMass() * WheelFriction * TyreHealthFactor * 2.0f;
        VehicleBody->AddForceAtLocation(Longitudinal * LongForce + Lateral * SideForce, Hit.ImpactPoint);
    }
}

void ANaijaCityVehiclePawn::ApplyVehicleInput(float DeltaSeconds)
{
    if (!VehicleBody || !VehicleBody->IsSimulatingPhysics()) return;

    if (FMath::Abs(SteeringInput) > KINDA_SMALL_NUMBER && GetSpeedKmh() > 2.0f)
    {
        const float SpeedFactor = FMath::Clamp(GetSpeedKmh() / 100.0f, 0.15f, 1.0f);
        VehicleBody->AddTorqueInRadians(FVector::UpVector * SteeringTorque * SteeringInput * SpeedFactor, NAME_None, true);
    }
}

void ANaijaCityVehiclePawn::UpdateCockpitControls(float DeltaSeconds)
{
    if (SteeringWheelPivot)
    {
        const FRotator Target = FRotator(0.0f, 0.0f, SteeringInput * 450.0f);
        SteeringWheelPivot->SetRelativeRotation(FMath::RInterpTo(SteeringWheelPivot->GetRelativeRotation(), Target, DeltaSeconds, 10.0f));
    }
}

void ANaijaCityVehiclePawn::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    ApplyVehicleInput(DeltaSeconds);
    ApplySuspensionAndTyreForces(DeltaSeconds);
    UpdateCockpitControls(DeltaSeconds);
    UpdateDoorAndWindowAnimation(DeltaSeconds);
    UpdateAutomaticTransmission();
    UpdateVehicleLights();
    UpdateWheelVisuals(DeltaSeconds);
}

void ANaijaCityVehiclePawn::EnterVehicle(ANaijaCityPlayerCharacter* Character)
{
    if (!IsValid(Character) || !Character->GetController() || GetSpeedKmh() > 1.0f) return;
    PreviousDriver = Character;
    Character->GetController()->Possess(this);
}

void ANaijaCityVehiclePawn::ExitVehicle()
{
    ANaijaCityPlayerCharacter* Character = PreviousDriver.Get();
    AController* VehicleController = GetController();
    if (!IsValid(Character) || !IsValid(VehicleController)) return;

    const FVector ExitLocation = GetActorLocation() - GetActorRightVector() * 220.0f + FVector(0.0f, 0.0f, 30.0f);
    Character->SetActorLocation(ExitLocation, false, nullptr, ETeleportType::TeleportPhysics);
    VehicleController->Possess(Character);
    PreviousDriver.Reset();
    ThrottleInput = 0.0f;
    SteeringInput = 0.0f;
    BrakeInput = 0.0f;
}

void ANaijaCityVehiclePawn::ToggleHeadlights()
{
    bHeadlightsOn = !bHeadlightsOn;
    if (HeadlightLeft) HeadlightLeft->SetIntensity(bHeadlightsOn ? 9000.0f : 0.0f);
    if (HeadlightRight) HeadlightRight->SetIntensity(bHeadlightsOn ? 9000.0f : 0.0f);
}

void ANaijaCityVehiclePawn::SetIndicator(int32 Direction)
{
    IndicatorDirection = FMath::Clamp(Direction, -1, 1);
}

void ANaijaCityVehiclePawn::RepairVehicle()
{
    VehicleCondition = 100.0f;
    EngineCondition = 100.0f;
    BodyCondition = 100.0f;
    TyreCondition = 100.0f;
    if (VehicleBody)
    {
        VehicleBody->SetPhysicsLinearVelocity(FVector::ZeroVector);
        VehicleBody->SetPhysicsAngularVelocityInRadians(FVector::ZeroVector);
    }
    if (DefaultPaint) SetVehiclePaint(DefaultPaint);
}

void ANaijaCityVehiclePawn::SetVehiclePaint(UMaterialInterface* NewPaint)
{
    if (!IsValid(NewPaint) || !VehicleBody) return;
    CurrentPaint = NewPaint;
    VehicleBody->SetMaterial(0, NewPaint);
}

void ANaijaCityVehiclePawn::ToggleDoors()
{
    bDoorsOpen = !bDoorsOpen;
}

void ANaijaCityVehiclePawn::ToggleWindows()
{
    bWindowsOpen = !bWindowsOpen;
}

void ANaijaCityVehiclePawn::UpdateDoorAndWindowAnimation(float DeltaSeconds)
{
    for (int32 Index = 0; Index < DoorPivots.Num(); ++Index)
    {
        USceneComponent* Door = DoorPivots[Index];
        if (!IsValid(Door) || !ClosedDoorTransforms.IsValidIndex(Index)) continue;

        const FTransform& Closed = ClosedDoorTransforms[Index];
        const float SideSign = (Index % 2 == 0) ? -1.0f : 1.0f;
        const FRotator TargetRotation = Closed.GetRotation().Rotator() +
            FRotator(0.0f, bDoorsOpen ? SideSign * 62.0f : 0.0f, 0.0f);
        Door->SetRelativeRotation(FMath::RInterpTo(
            Door->GetRelativeRotation(), TargetRotation, DeltaSeconds, 5.0f));
    }

    for (int32 Index = 0; Index < WindowPanels.Num(); ++Index)
    {
        USceneComponent* Window = WindowPanels[Index];
        if (!IsValid(Window) || !ClosedWindowLocations.IsValidIndex(Index)) continue;

        const FVector TargetLocation = ClosedWindowLocations[Index] +
            FVector(0.0f, 0.0f, bWindowsOpen ? -38.0f : 0.0f);
        Window->SetRelativeLocation(FMath::VInterpTo(
            Window->GetRelativeLocation(), TargetLocation, DeltaSeconds, 4.0f));
    }
}

void ANaijaCityVehiclePawn::ApplyDamage(float DamageAmount)
{
    const float Damage = FMath::Max(0.0f, DamageAmount);
    BodyCondition = FMath::Clamp(BodyCondition - Damage, 0.0f, 100.0f);
    VehicleCondition = FMath::Min(EngineCondition, FMath::Min(BodyCondition, TyreCondition));
}

void ANaijaCityVehiclePawn::ApplyUpgrade(ENaijaCityVehicleUpgrade Upgrade, float Strength)
{
    const float Amount = FMath::Max(0.0f, Strength);
    switch (Upgrade)
    {
        case ENaijaCityVehicleUpgrade::Engine:
            DriveForce += Amount;
            EngineCondition = 100.0f;
            break;
        case ENaijaCityVehicleUpgrade::Brakes:
            BrakeStrength += Amount;
            break;
        case ENaijaCityVehicleUpgrade::Suspension:
            for (FNaijaCityWheelSetup& Wheel : WheelSetups)
            {
                Wheel.SpringStrength += Amount;
                Wheel.DamperStrength += Amount * 0.1f;
            }
            break;
        case ENaijaCityVehicleUpgrade::Handling:
            WheelFriction += Amount;
            break;
        default:
            break;
    }
}

void ANaijaCityVehiclePawn::UpdateAutomaticTransmission()
{
    const float Speed = GetSpeedKmh();
    if (ThrottleInput < -0.1f && Speed < 3.0f)
    {
        CurrentGear = -1.0f;
    }
    else if (Speed < 2.0f)
    {
        CurrentGear = 1.0f;
    }
    else if (Speed < 35.0f)
    {
        CurrentGear = 1.0f;
    }
    else if (Speed < 70.0f)
    {
        CurrentGear = 2.0f;
    }
    else if (Speed < 115.0f)
    {
        CurrentGear = 3.0f;
    }
    else
    {
        CurrentGear = 4.0f;
    }
}

void ANaijaCityVehiclePawn::UpdateVehicleLights()
{
    for (const TObjectPtr<UPointLightComponent>& Light : BrakeLights)
    {
        if (IsValid(Light)) Light->SetIntensity(BrakeInput > 0.05f ? 1800.0f : 0.0f);
    }

    if (IsValid(ReverseLight))
    {
        ReverseLight->SetIntensity(ThrottleInput < -0.05f ? 1200.0f : 0.0f);
    }

    const float Now = GetWorld() ? GetWorld()->GetTimeSeconds() : 0.0f;
    if (Now - LastIndicatorUpdate >= 0.45f)
    {
        LastIndicatorUpdate = Now;
        bIndicatorVisible = !bIndicatorVisible;
    }

    for (int32 Index = 0; Index < IndicatorLights.Num(); ++Index)
    {
        if (!IsValid(IndicatorLights[Index])) continue;
        const bool bSelected = (IndicatorDirection == 1 && Index % 2 == 1) ||
                               (IndicatorDirection == -1 && Index % 2 == 0);
        IndicatorLights[Index]->SetIntensity(bSelected && bIndicatorVisible ? 1400.0f : 0.0f);
    }
}

void ANaijaCityVehiclePawn::UpdateWheelVisuals(float DeltaSeconds)
{
    if (!VehicleBody) return;
    const float AngularSpeed = FVector::DotProduct(
        VehicleBody->GetPhysicsAngularVelocityInRadians(), GetActorRightVector());
    const float ForwardSpeed = FVector::DotProduct(
        VehicleBody->GetPhysicsLinearVelocity(), GetActorForwardVector());

    for (int32 Index = 0; Index < WheelVisuals.Num(); ++Index)
    {
        UStaticMeshComponent* WheelMesh = WheelVisuals[Index];
        if (!IsValid(WheelMesh)) continue;

        const FRotator Rest = WheelRestRotations.IsValidIndex(Index)
            ? WheelRestRotations[Index] : WheelMesh->GetRelativeRotation();
        const float Spin = ForwardSpeed / 34.0f * DeltaSeconds * 57.29578f;
        const float SteerYaw = Index < 2 ? SteeringInput * 32.0f : 0.0f;
        WheelMesh->SetRelativeRotation(Rest + FRotator(0.0f, SteerYaw, Spin + AngularSpeed * DeltaSeconds * 57.29578f));
    }
}
