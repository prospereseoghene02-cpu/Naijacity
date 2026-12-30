#pragma once

#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "NaijaCityVehiclePawn.h"
#include "NaijaCityVehicleOwnershipComponent.h"
#include "NaijaCityGaragePurchaseLibrary.generated.h"

class ANaijaCityPlayerCharacter;

UCLASS()
class NAIJACITY_API UNaijaCityGaragePurchaseLibrary : public UBlueprintFunctionLibrary
{
    GENERATED_BODY()

public:
    UFUNCTION(BlueprintCallable, Category="Naija City|Garage|Transactions")
    static bool PurchaseVehicleUpgrade(
        ANaijaCityPlayerCharacter* Player,
        UNaijaCityVehicleOwnershipComponent* Ownership,
        ANaijaCityVehiclePawn* Vehicle,
        FGuid VehicleInstanceId,
        ENaijaCityVehicleUpgrade Upgrade,
        int32 PriceNaira,
        float UpgradeStrength,
        FText& OutFailureReason);

    UFUNCTION(BlueprintCallable, Category="Naija City|Garage|Transactions")
    static bool PurchaseVehiclePaint(
        ANaijaCityPlayerCharacter* Player,
        UNaijaCityVehicleOwnershipComponent* Ownership,
        ANaijaCityVehiclePawn* Vehicle,
        FGuid VehicleInstanceId,
        FName PaintId,
        UMaterialInterface* PaintMaterial,
        int32 PriceNaira,
        FText& OutFailureReason);
};
