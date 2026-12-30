#pragma once

#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "NaijaCityMissionDefinition.h"
#include "NaijaCityMissionComponent.generated.h"

DECLARE_DYNAMIC_MULTICAST_DELEGATE_TwoParams(FNaijaCityObjectiveUpdated, int32, ObjectiveIndex, int32, CurrentCount);
DECLARE_DYNAMIC_MULTICAST_DELEGATE(FNaijaCityMissionCompleted);

UCLASS(ClassGroup=(NaijaCity), meta=(BlueprintSpawnableComponent))
class NAIJACITY_API UNaijaCityMissionComponent : public UActorComponent
{
    GENERATED_BODY()

public:
    UNaijaCityMissionComponent();

    UFUNCTION(BlueprintCallable, Category = "Naija City|Mission")
    void StartMission(UNaijaCityMissionDefinition* Mission);

    UFUNCTION(BlueprintCallable, Category = "Naija City|Mission")
    void AddObjectiveProgress(FName ObjectiveId, int32 Amount = 1);

    UFUNCTION(BlueprintPure, Category = "Naija City|Mission")
    bool IsMissionActive() const { return bMissionActive; }

    UFUNCTION(BlueprintPure, Category = "Naija City|Mission")
    bool IsMissionComplete() const { return bMissionComplete; }

    UPROPERTY(BlueprintAssignable, Category = "Naija City|Mission")
    FNaijaCityObjectiveUpdated OnObjectiveUpdated;

    UPROPERTY(BlueprintAssignable, Category = "Naija City|Mission")
    FNaijaCityMissionCompleted OnMissionCompleted;

private:
    UPROPERTY()
    TObjectPtr<UNaijaCityMissionDefinition> ActiveMission;

    UPROPERTY()
    TArray<int32> ObjectiveProgress;

    bool bMissionActive = false;
    bool bMissionComplete = false;

    void CheckMissionCompletion();
};
