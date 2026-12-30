#include "NaijaCityMissionComponent.h"

UNaijaCityMissionComponent::UNaijaCityMissionComponent()
{
    PrimaryComponentTick.bCanEverTick = false;
}

void UNaijaCityMissionComponent::StartMission(UNaijaCityMissionDefinition* Mission)
{
    ActiveMission = Mission;
    ObjectiveProgress.Reset();
    bMissionActive = IsValid(ActiveMission) && !ActiveMission->Objectives.IsEmpty();
    bMissionComplete = false;

    if (!bMissionActive)
    {
        return;
    }

    ObjectiveProgress.Init(0, ActiveMission->Objectives.Num());
    CheckMissionCompletion();
}

void UNaijaCityMissionComponent::AddObjectiveProgress(FName ObjectiveId, int32 Amount)
{
    if (!bMissionActive || bMissionComplete || Amount <= 0 || !ActiveMission)
    {
        return;
    }

    for (int32 Index = 0; Index < ActiveMission->Objectives.Num(); ++Index)
    {
        const FNaijaCityMissionObjective& Objective = ActiveMission->Objectives[Index];
        if (Objective.ObjectiveId != ObjectiveId)
        {
            continue;
        }

        const int32 Required = FMath::Max(1, Objective.RequiredCount);
        ObjectiveProgress[Index] = FMath::Clamp(ObjectiveProgress[Index] + Amount, 0, Required);
        OnObjectiveUpdated.Broadcast(Index, ObjectiveProgress[Index]);
        CheckMissionCompletion();
        return;
    }
}

void UNaijaCityMissionComponent::CheckMissionCompletion()
{
    if (!bMissionActive || !ActiveMission)
    {
        return;
    }

    for (int32 Index = 0; Index < ActiveMission->Objectives.Num(); ++Index)
    {
        const int32 Required = FMath::Max(1, ActiveMission->Objectives[Index].RequiredCount);
        if (!ObjectiveProgress.IsValidIndex(Index) || ObjectiveProgress[Index] < Required)
        {
            return;
        }
    }

    bMissionComplete = true;
    bMissionActive = false;
    OnMissionCompleted.Broadcast();
}
