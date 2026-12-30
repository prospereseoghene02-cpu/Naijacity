#include "NaijaCityGarageServiceComponent.h"

UNaijaCityGarageServiceComponent::UNaijaCityGarageServiceComponent()
{
    PrimaryComponentTick.bCanEverTick = false;
}

bool UNaijaCityGarageServiceComponent::PurchaseRepair(
    ANaijaCityVehiclePawn* Vehicle, int64 PlayerCash, int64& RemainingCash)
{
    RemainingCash = PlayerCash;
    if (!IsValid(Vehicle) || PlayerCash < FullRepairPrice ||
        Vehicle->GetSpeedKmh() > MaximumServiceSpeedKmh)
    {
        return false;
    }

    Vehicle->RepairVehicle();
    RemainingCash = PlayerCash - FullRepairPrice;
    return true;
}

bool UNaijaCityGarageServiceComponent::PurchasePaint(
    ANaijaCityVehiclePawn* Vehicle, UMaterialInterface* Paint,
    int64 Price, int64 PlayerCash, int64& RemainingCash)
{
    RemainingCash = PlayerCash;
    if (!IsValid(Vehicle) || !IsValid(Paint) || Price < 0 ||
        PlayerCash < Price || Vehicle->GetSpeedKmh() > MaximumServiceSpeedKmh)
    {
        return false;
    }

    Vehicle->SetVehiclePaint(Paint);
    RemainingCash = PlayerCash - Price;
    return true;
}

bool UNaijaCityGarageServiceComponent::PurchaseUpgrade(
    ANaijaCityVehiclePawn* Vehicle, ENaijaCityVehicleUpgrade Upgrade,
    float Strength, int64 Price, int64 PlayerCash, int64& RemainingCash)
{
    RemainingCash = PlayerCash;
    if (!IsValid(Vehicle) || Price < 0 || Strength <= 0.0f ||
        PlayerCash < Price || Vehicle->GetSpeedKmh() > MaximumServiceSpeedKmh)
    {
        return false;
    }

    Vehicle->ApplyUpgrade(Upgrade, Strength);
    RemainingCash = PlayerCash - Price;
    return true;
}
