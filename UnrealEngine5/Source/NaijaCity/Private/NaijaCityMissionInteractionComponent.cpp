#include "NaijaCityMissionInteractionComponent.h"

#include "NaijaCityPlayerCharacter.h"
#include "NaijaCityMissionComponent.h"

bool UNaijaCityMissionInteractionComponent::TryInteract(ANaijaCityPlayerCharacter* PlayerCharacter)
{
    if (bOneTimeInteraction && bHasBeenUsed)
    {
        return false;
    }

    if (!IsValid(PlayerCharacter) || ObjectiveId.IsNone())
    {
        return false;
    }

    UNaijaCityMissionComponent* MissionComponent = PlayerCharacter->GetMissionComponent();
    if (!IsValid(MissionComponent) || !MissionComponent->IsMissionActive())
    {
        return false;
    }

    MissionComponent->AddObjectiveProgress(ObjectiveId, FMath::Max(1, ProgressAmount));
    bHasBeenUsed = true;
    return true;
}
