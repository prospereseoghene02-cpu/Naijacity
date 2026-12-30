#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "NaijaCityPlayerCharacter.generated.h"

class UNaijaCityMissionComponent;

UCLASS()
class NAIJACITY_API ANaijaCityPlayerCharacter : public ACharacter
{
    GENERATED_BODY()

public:
    ANaijaCityPlayerCharacter();

    UFUNCTION(BlueprintPure, Category = "Naija City|Mission")
    UNaijaCityMissionComponent* GetMissionComponent() const { return MissionComponent; }

protected:
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Naija City|Mission")
    TObjectPtr<UNaijaCityMissionComponent> MissionComponent;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Naija City|Interaction", meta = (ClampMin = "50.0"))
    float InteractionTraceDistance = 350.0f;

    void MoveForward(float Value);
    void MoveRight(float Value);
    void Turn(float Value);
    void LookUp(float Value);
    void Interact();
};
