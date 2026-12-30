#pragma once

#include "CoreMinimal.h"
#include "Engine/PrimaryDataAsset.h"
#include "NaijaCityMissionDefinition.generated.h"

USTRUCT(BlueprintType)
struct FNaijaCityMissionObjective
{
    GENERATED_BODY()

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Mission")
    FName ObjectiveId = NAME_None;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Mission")
    FText Description;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Mission", meta = (ClampMin = "1"))
    int32 RequiredCount = 1;
};

UCLASS(BlueprintType)
class NAIJACITY_API UNaijaCityMissionDefinition : public UPrimaryDataAsset
{
    GENERATED_BODY()

public:
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Mission")
    FName MissionId = NAME_None;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Mission")
    FText MissionTitle;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Mission", meta = (MultiLine = "true"))
    FText MissionBrief;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Mission")
    TArray<FNaijaCityMissionObjective> Objectives;
};
