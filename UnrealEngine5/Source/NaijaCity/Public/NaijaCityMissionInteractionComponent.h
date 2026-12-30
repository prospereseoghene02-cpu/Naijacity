#pragma once

#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "NaijaCityMissionInteractionComponent.generated.h"

class ANaijaCityPlayerCharacter;

UCLASS(ClassGroup=(NaijaCity), meta=(BlueprintSpawnableComponent))
class NAIJACITY_API UNaijaCityMissionInteractionComponent : public UActorComponent
{
    GENERATED_BODY()

public:
    UFUNCTION(BlueprintCallable, Category = "Naija City|Interaction")
    bool TryInteract(ANaijaCityPlayerCharacter* PlayerCharacter);

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Naija City|Interaction")
    FText InteractionPrompt;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Naija City|Interaction")
    FName ObjectiveId = NAME_None;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Naija City|Interaction", meta = (ClampMin = "1"))
    int32 ProgressAmount = 1;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Naija City|Interaction")
    bool bOneTimeInteraction = true;

private:
    bool bHasBeenUsed = false;
};
