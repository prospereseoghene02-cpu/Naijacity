#pragma once

#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "NaijaCityVehiclePawn.h"
#include "NaijaCityGarageServiceComponent.generated.h"

UCLASS(ClassGroup=(NaijaCity), meta=(BlueprintSpawnableComponent))
class NAIJACITY_API UNaijaCityGarageServiceComponent : public UActorComponent
{
    GENERATED_BODY()

public:
    UNaijaCityGarageServiceComponent();

    UFUNCTION(BlueprintPure, Category="Naija City|Garage")
    ANaijaCityVehiclePawn* GetTargetVehicle() const { return TargetVehicle; }

    UFUNCTION(BlueprintCallable, Category="Naija City|Garage")
    void SetTargetVehicle(ANaijaCityVehiclePawn* Vehicle) { TargetVehicle = Vehicle; }

    UFUNCTION(BlueprintCallable, Category="Naija City|Garage")
    bool PurchaseRepair(ANaijaCityVehiclePawn* Vehicle, int64 PlayerCash, int64& RemainingCash);

    UFUNCTION(BlueprintCallable, Category="Naija City|Garage")
    bool PurchasePaint(ANaijaCityVehiclePawn* Vehicle, UMaterialInterface* Paint, int64 Price, int64 PlayerCash, int64& RemainingCash);

    UFUNCTION(BlueprintCallable, Category="Naija City|Garage")
    bool PurchaseUpgrade(ANaijaCityVehiclePawn* Vehicle, ENaijaCityVehicleUpgrade Upgrade, float Strength, int64 Price, int64 PlayerCash, int64& RemainingCash);

protected:
    UPROPERTY(EditInstanceOnly, BlueprintReadWrite, Category="Naija City|Garage")
    TObjectPtr<ANaijaCityVehiclePawn> TargetVehicle;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category="Naija City|Garage|Pricing", meta=(ClampMin="0"))
    int64 FullRepairPrice = 250000;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category="Naija City|Garage|Rules", meta=(ClampMin="0.0"))
    float MaximumServiceSpeedKmh = 1.0f;
};
