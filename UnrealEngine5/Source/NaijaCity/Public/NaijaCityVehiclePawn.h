#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Pawn.h"
#include "NaijaCityVehiclePawn.generated.h"

class UCameraComponent;
class USpringArmComponent;
class UStaticMeshComponent;

UCLASS()
class NAIJACITY_API ANaijaCityVehiclePawn : public APawn
{
    GENERATED_BODY()

public:
    ANaijaCityVehiclePawn();

protected:
    virtual void BeginPlay() override;
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Naija City|Vehicle")
    TObjectPtr<UStaticMeshComponent> VehicleBody;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Naija City|Vehicle|Camera")
    TObjectPtr<USpringArmComponent> ChaseCameraArm;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Naija City|Vehicle|Camera")
    TObjectPtr<UCameraComponent> ChaseCamera;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Naija City|Vehicle|Camera")
    TObjectPtr<UCameraComponent> CockpitCamera;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Naija City|Vehicle|Handling", meta = (ClampMin = "1000.0"))
    float DriveForce = 950000.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Naija City|Vehicle|Handling", meta = (ClampMin = "1000.0"))
    float SteeringTorque = 180000000.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Naija City|Vehicle|Handling", meta = (ClampMin = "0.0"))
    float BrakeStrength = 5.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Naija City|Vehicle|Handling", meta = (ClampMin = "0.0"))
    float MaximumSpeedKmh = 190.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Naija City|Vehicle|Camera")
    bool bStartInChaseCamera = true;

    float ThrottleInput = 0.0f;
    float SteeringInput = 0.0f;
    float BrakeInput = 0.0f;
    float DefaultLinearDamping = 0.08f;
    bool bUsingChaseCamera = true;

    void SetThrottle(float Value);
    void SetSteering(float Value);
    void SetBrake(float Value);
    void ToggleCamera();
    void ApplyVehicleInput(float DeltaSeconds);
    void UpdateCameraMode();
};
