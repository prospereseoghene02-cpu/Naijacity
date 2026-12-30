#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "NaijaCityMissionTrigger.generated.h"

class UBoxComponent;
class UPrimitiveComponent;
struct FHitResult;
class UNaijaCityMissionDefinition;

UCLASS()
class NAIJACITY_API ANaijaCityMissionTrigger : public AActor
{
    GENERATED_BODY()

public:
    ANaijaCityMissionTrigger();

protected:
    virtual void BeginPlay() override;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Naija City|Mission")
    TObjectPtr<UBoxComponent> TriggerVolume;

    UPROPERTY(EditInstanceOnly, BlueprintReadOnly, Category = "Naija City|Mission")
    TObjectPtr<UNaijaCityMissionDefinition> MissionToStart;

    UPROPERTY(EditInstanceOnly, BlueprintReadOnly, Category = "Naija City|Mission")
    bool bTriggerOnce = true;

    bool bHasTriggered = false;

    UFUNCTION()
    void HandleBeginOverlap(UPrimitiveComponent* OverlappedComponent, AActor* OtherActor,
        UPrimitiveComponent* OtherComponent, int32 OtherBodyIndex, bool bFromSweep,
        const FHitResult& SweepResult);
};
