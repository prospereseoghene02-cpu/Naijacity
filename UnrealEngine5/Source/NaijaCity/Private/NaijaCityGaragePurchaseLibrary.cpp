#include "NaijaCityGaragePurchaseLibrary.h"

#include "NaijaCityPlayerCharacter.h"

namespace
{
    bool ValidateGaragePurchase(
        ANaijaCityPlayerCharacter* Player,
        UNaijaCityVehicleOwnershipComponent* Ownership,
        ANaijaCityVehiclePawn* Vehicle,
        FGuid VehicleInstanceId,
        int32 PriceNaira,
        FNaijaCityOwnedVehicleRecord& OutRecord,
        FText& OutFailureReason)
    {
        if (!IsValid(Player) || !IsValid(Ownership) || !IsValid(Vehicle))
        {
            OutFailureReason = FText::FromString(TEXT("Garage purchase is unavailable."));
            return false;
        }

        if (!VehicleInstanceId.IsValid() || !Ownership->OwnsVehicle(VehicleInstanceId) ||
            !Ownership->GetOwnedVehicle(VehicleInstanceId, OutRecord))
        {
            OutFailureReason = FText::FromString(TEXT("You do not own this vehicle."));
            return false;
        }

        if (PriceNaira < 0)
        {
            OutFailureReason = FText::FromString(TEXT("This service has an invalid price."));
            return false;
        }

        if (Vehicle->GetSpeedKmh() > 1.0f)
        {
            OutFailureReason = FText::FromString(TEXT("Stop the vehicle before using the garage."));
            return false;
        }

        if (Player->GetPlayerCash() < PriceNaira)
        {
            OutFailureReason = FText::FromString(TEXT("You do not have enough Naira."));
            return false;
        }

        OutFailureReason = FText::GetEmpty();
        return true;
    }
}

bool UNaijaCityGaragePurchaseLibrary::PurchaseVehicleUpgrade(
    ANaijaCityPlayerCharacter* Player,
    UNaijaCityVehicleOwnershipComponent* Ownership,
    ANaijaCityVehiclePawn* Vehicle,
    FGuid VehicleInstanceId,
    ENaijaCityVehicleUpgrade Upgrade,
    int32 PriceNaira,
    float UpgradeStrength,
    FText& OutFailureReason)
{
    FNaijaCityOwnedVehicleRecord Record;
    if (!ValidateGaragePurchase(Player, Ownership, Vehicle, VehicleInstanceId,
        PriceNaira, Record, OutFailureReason))
    {
        return false;
    }

    if (!FMath::IsFinite(UpgradeStrength) || UpgradeStrength <= 0.0f)
    {
        OutFailureReason = FText::FromString(TEXT("This upgrade is not configured correctly."));
        return false;
    }

    int32* UpgradeLevel = nullptr;
    switch (Upgrade)
    {
        case ENaijaCityVehicleUpgrade::Engine: UpgradeLevel = &Record.EngineUpgradeLevel; break;
        case ENaijaCityVehicleUpgrade::Brakes: UpgradeLevel = &Record.BrakeUpgradeLevel; break;
        case ENaijaCityVehicleUpgrade::Suspension: UpgradeLevel = &Record.SuspensionUpgradeLevel; break;
        case ENaijaCityVehicleUpgrade::Handling: UpgradeLevel = &Record.HandlingUpgradeLevel; break;
        default:
            OutFailureReason = FText::FromString(TEXT("Unknown upgrade type."));
            return false;
    }

    if (!UpgradeLevel || *UpgradeLevel >= 5)
    {
        OutFailureReason = FText::FromString(TEXT("This upgrade is already at its maximum level."));
        return false;
    }

    ++(*UpgradeLevel);
    if (!Ownership->UpdateVehicleRecord(Record))
    {
        OutFailureReason = FText::FromString(TEXT("Could not update the vehicle record."));
        return false;
    }

    // All validation and record mutation succeeded; spend the player's cash before
    // applying the non-failing runtime upgrade operation.
    if (!Player->TrySpendCash(PriceNaira))
    {
        --(*UpgradeLevel);
        Ownership->UpdateVehicleRecord(Record);
        OutFailureReason = FText::FromString(TEXT("You do not have enough Naira."));
        return false;
    }

    Vehicle->ApplyUpgrade(Upgrade, UpgradeStrength);
    OutFailureReason = FText::GetEmpty();
    return true;
}

bool UNaijaCityGaragePurchaseLibrary::PurchaseVehiclePaint(
    ANaijaCityPlayerCharacter* Player,
    UNaijaCityVehicleOwnershipComponent* Ownership,
    ANaijaCityVehiclePawn* Vehicle,
    FGuid VehicleInstanceId,
    FName PaintId,
    UMaterialInterface* PaintMaterial,
    int32 PriceNaira,
    FText& OutFailureReason)
{
    FNaijaCityOwnedVehicleRecord Record;
    if (!ValidateGaragePurchase(Player, Ownership, Vehicle, VehicleInstanceId,
        PriceNaira, Record, OutFailureReason))
    {
        return false;
    }

    if (PaintId.IsNone() || !IsValid(PaintMaterial))
    {
        OutFailureReason = FText::FromString(TEXT("This paint option is unavailable."));
        return false;
    }

    const FName PreviousPaintId = Record.PaintId;
    Record.PaintId = PaintId;
    if (!Ownership->UpdateVehicleRecord(Record))
    {
        OutFailureReason = FText::FromString(TEXT("Could not update the vehicle record."));
        return false;
    }

    if (!Player->TrySpendCash(PriceNaira))
    {
        Record.PaintId = PreviousPaintId;
        Ownership->UpdateVehicleRecord(Record);
        OutFailureReason = FText::FromString(TEXT("You do not have enough Naira."));
        return false;
    }

    Vehicle->SetVehiclePaint(PaintMaterial);
    OutFailureReason = FText::GetEmpty();
    return true;
}
