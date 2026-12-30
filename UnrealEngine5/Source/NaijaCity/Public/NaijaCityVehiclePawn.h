#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Pawn.h"
#include "NaijaCityVehiclePawn.generated.h"

class UCameraComponent;
class USpringArmComponent;
class UStaticMeshComponent;
class UPointLightComponent;
class UMaterialInterface;
class USceneComponent;
class ANaijaCityPlayerCharacter;

UENUM(BlueprintType)
enum class ENaijaCityVehicleUpgrade : uint8
{
    Engine,
    Brakes,
    Suspension,
    Handling
};

USTRUCT(BlueprintType)
struct FNaijaCityWheelSetup
{
    GENERATED_BODY()

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Wheel")
    FVector LocalPosition = FVector::ZeroVector;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Wheel", meta=(ClampMin="5.0"))
    float Radius = 34.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Wheel", meta=(ClampMin="1.0"))
    float SuspensionRestLength = 45.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Wheel", meta=(ClampMin="0.0"))
    float SpringStrength = 42000.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Wheel", meta=(ClampMin="0.0"))
    float DamperStrength = 5200.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Wheel")
    bool bSteer = false;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Wheel")
    bool bDrive = true;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Wheel")
    bool bBrake = true;
};

UCLASS()
class NAIJACITY_API ANaijaCityVehiclePawn : public APawn
{
    GENERATED_BODY()

public:
    ANaijaCityVehiclePawn();
    virtual void Tick(float DeltaSeconds) override;

    UFUNCTION(BlueprintCallable, Category="Naija City|Vehicle")
    void EnterVehicle(ANaijaCityPlayerCharacter* Character);

    UFUNCTION(BlueprintCallable, Category="Naija City|Vehicle")
    void ExitVehicle();

    UFUNCTION(BlueprintCallable, Category="Naija City|Vehicle")
    void ToggleHeadlights();

    UFUNCTION(BlueprintCallable, Category="Naija City|Vehicle")
    void SetIndicator(int32 Direction);

    UFUNCTION(BlueprintCallable, Category="Naija City|Vehicle|Doors")
    void ToggleDoors();

    UFUNCTION(BlueprintCallable, Category="Naija City|Vehicle|Windows")
    void ToggleWindows();

    UFUNCTION(BlueprintCallable, Category="Naija City|Vehicle|Garage")
    void RepairVehicle();

    UFUNCTION(BlueprintCallable, Category="Naija City|Vehicle|Garage")
    void SetVehiclePaint(UMaterialInterface* NewPaint);

    UFUNCTION(BlueprintPure, Category="Naija City|Vehicle")
    float GetSpeedKmh() const;

    UFUNCTION(BlueprintCallable, Category="Naija City|Vehicle|Damage")
    void ApplyDamage(float DamageAmount);

    UFUNCTION(BlueprintCallable, Category="Naija City|Vehicle|Garage")
    void ApplyUpgrade(ENaijaCityVehicleUpgrade Upgrade, float Strength);

    UFUNCTION(BlueprintCallable, Category="Naija City|Vehicle|Controls")
    void SetMobileThrottle(float Value);

    UFUNCTION(BlueprintCallable, Category="Naija City|Vehicle|Controls")
    void SetMobileSteering(float Value);

    UFUNCTION(BlueprintCallable, Category="Naija City|Vehicle|Controls")
    void SetMobileBrake(float Value);

protected:
    virtual void BeginPlay() override;
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Naija City|Vehicle")
    TObjectPtr<UStaticMeshComponent> VehicleBody;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Naija City|Vehicle|Camera")
    TObjectPtr<USpringArmComponent> ChaseCameraArm;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Naija City|Vehicle|Camera")
    TObjectPtr<UCameraComponent> ChaseCamera;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Naija City|Vehicle|Camera")
    TObjectPtr<UCameraComponent> CockpitCamera;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Naija City|Vehicle|Lights")
    TObjectPtr<UPointLightComponent> HeadlightLeft;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Naija City|Vehicle|Lights")
    TObjectPtr<UPointLightComponent> HeadlightRight;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Wheels")
    TArray<FNaijaCityWheelSetup> WheelSetups;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Wheels")
    TArray<TObjectPtr<UStaticMeshComponent>> WheelVisuals;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Lights")
    TArray<TObjectPtr<UPointLightComponent>> IndicatorLights;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Lights")
    TArray<TObjectPtr<UPointLightComponent>> BrakeLights;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Lights")
    TObjectPtr<UPointLightComponent> ReverseLight;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Wheels")
    float WheelFriction = 1.8f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Wheels")
    float MaximumSuspensionForce = 85000.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Vehicle|Handling")
    float DriveForce = 950000.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Vehicle|Handling")
    float SteeringTorque = 180000000.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Vehicle|Handling")
    float BrakeStrength = 5.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Vehicle|Handling")
    float MaximumSpeedKmh = 190.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Vehicle|Camera")
    bool bStartInChaseCamera = true;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Condition", meta=(ClampMin="0.0", ClampMax="100.0"))
    float VehicleCondition = 100.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Condition", meta=(ClampMin="0.0", ClampMax="100.0"))
    float EngineCondition = 100.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Condition", meta=(ClampMin="0.0", ClampMax="100.0"))
    float BodyCondition = 100.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Condition", meta=(ClampMin="0.0", ClampMax="100.0"))
    float TyreCondition = 100.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Condition")
    TObjectPtr<UMaterialInterface> DefaultPaint;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Condition")
    TObjectPtr<UMaterialInterface> CurrentPaint;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Doors")
    TArray<TObjectPtr<USceneComponent>> DoorPivots;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Windows")
    TArray<TObjectPtr<USceneComponent>> WindowPanels;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Cockpit")
    TObjectPtr<USceneComponent> SteeringWheelPivot;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Cockpit")
    TObjectPtr<USceneComponent> DriverHandLeftTarget;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Naija City|Vehicle|Cockpit")
    TObjectPtr<USceneComponent> DriverHandRightTarget;

    float ThrottleInput = 0.0f;
    float SteeringInput = 0.0f;
    float BrakeInput = 0.0f;
    float DefaultLinearDamping = 0.08f;
    bool bUsingChaseCamera = true;
    bool bHeadlightsOn = false;
    float CurrentGear = 1.0f;
    float LastIndicatorUpdate = 0.0f;
    bool bIndicatorVisible = false;
    TArray<FRotator> WheelRestRotations;
    int32 IndicatorDirection = 0;
    bool bDoorsOpen = false;
    bool bWindowsOpen = false;
    TArray<FTransform> ClosedDoorTransforms;
    TArray<FVector> ClosedWindowLocations;
    TWeakObjectPtr<ANaijaCityPlayerCharacter> PreviousDriver;

    void SetThrottle(float Value);
    void SetSteering(float Value);
    void SetBrake(float Value);
    void ToggleCamera();
    void ApplyVehicleInput(float DeltaSeconds);
    void ApplySuspensionAndTyreForces(float DeltaSeconds);
    void UpdateCameraMode();
    void UpdateCockpitControls(float DeltaSeconds);
    void UpdateDoorAndWindowAnimation(float DeltaSeconds);
    void UpdateVehicleLights();
    void UpdateWheelVisuals(float DeltaSeconds);
    void UpdateAutomaticTransmission();
};
