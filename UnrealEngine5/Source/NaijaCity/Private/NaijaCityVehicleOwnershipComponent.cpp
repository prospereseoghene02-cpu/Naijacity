#include "NaijaCityVehicleOwnershipComponent.h"

UNaijaCityVehicleOwnershipComponent::UNaijaCityVehicleOwnershipComponent()
{
    PrimaryComponentTick.bCanEverTick = false;
}

int32 UNaijaCityVehicleOwnershipComponent::FindVehicleIndex(FGuid VehicleInstanceId) const
{
    if (!VehicleInstanceId.IsValid())
    {
        return INDEX_NONE;
    }

    return OwnedVehicles.IndexOfByPredicate(
        [&VehicleInstanceId](const FNaijaCityOwnedVehicleRecord& Record)
        {
            return Record.VehicleInstanceId == VehicleInstanceId;
        });
}

bool UNaijaCityVehicleOwnershipComponent::AddOwnedVehicle(
    FName VehicleDefinitionId, FGuid& OutVehicleInstanceId)
{
    OutVehicleInstanceId.Invalidate();

    if (VehicleDefinitionId.IsNone())
    {
        return false;
    }

    FNaijaCityOwnedVehicleRecord NewRecord;
    NewRecord.VehicleInstanceId = FGuid::NewGuid();
    NewRecord.VehicleDefinitionId = VehicleDefinitionId;
    NewRecord.bIsOwned = true;

    OwnedVehicles.Add(NewRecord);
    OutVehicleInstanceId = NewRecord.VehicleInstanceId;
    return true;
}

bool UNaijaCityVehicleOwnershipComponent::RemoveOwnedVehicle(FGuid VehicleInstanceId)
{
    const int32 Index = FindVehicleIndex(VehicleInstanceId);
    if (Index == INDEX_NONE)
    {
        return false;
    }

    OwnedVehicles.RemoveAt(Index);
    return true;
}

bool UNaijaCityVehicleOwnershipComponent::OwnsVehicle(FGuid VehicleInstanceId) const
{
    const int32 Index = FindVehicleIndex(VehicleInstanceId);
    return Index != INDEX_NONE && OwnedVehicles[Index].bIsOwned;
}

bool UNaijaCityVehicleOwnershipComponent::GetOwnedVehicle(
    FGuid VehicleInstanceId, FNaijaCityOwnedVehicleRecord& OutRecord) const
{
    const int32 Index = FindVehicleIndex(VehicleInstanceId);
    if (Index == INDEX_NONE)
    {
        return false;
    }

    OutRecord = OwnedVehicles[Index];
    return true;
}

bool UNaijaCityVehicleOwnershipComponent::UpdateVehicleRecord(
    const FNaijaCityOwnedVehicleRecord& UpdatedRecord)
{
    if (!UpdatedRecord.IsValidRecord())
    {
        return false;
    }

    const int32 Index = FindVehicleIndex(UpdatedRecord.VehicleInstanceId);
    if (Index == INDEX_NONE)
    {
        return false;
    }

    FNaijaCityOwnedVehicleRecord Sanitized = UpdatedRecord;
    Sanitized.EngineUpgradeLevel = FMath::Clamp(Sanitized.EngineUpgradeLevel, 0, 5);
    Sanitized.BrakeUpgradeLevel = FMath::Clamp(Sanitized.BrakeUpgradeLevel, 0, 5);
    Sanitized.SuspensionUpgradeLevel = FMath::Clamp(Sanitized.SuspensionUpgradeLevel, 0, 5);
    Sanitized.HandlingUpgradeLevel = FMath::Clamp(Sanitized.HandlingUpgradeLevel, 0, 5);
    Sanitized.EngineCondition = FMath::Clamp(Sanitized.EngineCondition, 0.0f, 100.0f);
    Sanitized.BodyCondition = FMath::Clamp(Sanitized.BodyCondition, 0.0f, 100.0f);
    Sanitized.TyreCondition = FMath::Clamp(Sanitized.TyreCondition, 0.0f, 100.0f);
    Sanitized.bIsOwned = true;

    OwnedVehicles[Index] = Sanitized;
    return true;
}
