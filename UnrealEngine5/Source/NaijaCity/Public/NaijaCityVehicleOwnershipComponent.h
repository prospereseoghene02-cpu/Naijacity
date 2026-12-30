#pragma once

#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "NaijaCityVehicleOwnershipComponent.generated.h"

USTRUCT(BlueprintType)
struct FNaijaCityOwnedVehicleRecord
{
    GENERATED_BODY()

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, SaveGame, Category="Naija City|Garage")
    FGuid VehicleInstanceId;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, SaveGame, Category="Naija City|Garage")
    FName VehicleDefinitionId = NAME_None;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, SaveGame, Category="Naija City|Garage")
    FName PaintId = NAME_None;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, SaveGame, Category="Naija City|Garage", meta=(ClampMin="0", ClampMax="5"))
    int32 EngineUpgradeLevel = 0;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, SaveGame, Category="Naija City|Garage", meta=(ClampMin="0", ClampMax="5"))
    int32 BrakeUpgradeLevel = 0;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, SaveGame, Category="Naija City|Garage", meta=(ClampMin="0", ClampMax="5"))
    int32 SuspensionUpgradeLevel = 0;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, SaveGame, Category="Naija City|Garage", meta=(ClampMin="0", ClampMax="5"))
    int32 HandlingUpgradeLevel = 0;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, SaveGame, Category="Naija City|Garage", meta=(ClampMin="0.0", ClampMax="100.0"))
    float EngineCondition = 100.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, SaveGame, Category="Naija City|Garage", meta=(ClampMin="0.0", ClampMax="100.0"))
    float BodyCondition = 100.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, SaveGame, Category="Naija City|Garage", meta=(ClampMin="0.0", ClampMax="100.0"))
    float TyreCondition = 100.0f;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, SaveGame, Category="Naija City|Garage")
    bool bIsOwned = true;

    bool IsValidRecord() const
    {
        return VehicleInstanceId.IsValid() && !VehicleDefinitionId.IsNone();
    }
};

UCLASS(ClassGroup=(NaijaCity), meta=(BlueprintSpawnableComponent))
class NAIJACITY_API UNaijaCityVehicleOwnershipComponent : public UActorComponent
{
    GENERATED_BODY()

public:
    UNaijaCityVehicleOwnershipComponent();

    UFUNCTION(BlueprintCallable, Category="Naija City|Garage|Ownership")
    bool AddOwnedVehicle(FName VehicleDefinitionId, FGuid& OutVehicleInstanceId);

    UFUNCTION(BlueprintCallable, Category="Naija City|Garage|Ownership")
    bool RemoveOwnedVehicle(FGuid VehicleInstanceId);

    UFUNCTION(BlueprintPure, Category="Naija City|Garage|Ownership")
    bool OwnsVehicle(FGuid VehicleInstanceId) const;

    UFUNCTION(BlueprintPure, Category="Naija City|Garage|Ownership")
    bool GetOwnedVehicle(FGuid VehicleInstanceId, FNaijaCityOwnedVehicleRecord& OutRecord) const;

    UFUNCTION(BlueprintCallable, Category="Naija City|Garage|Ownership")
    bool UpdateVehicleRecord(const FNaijaCityOwnedVehicleRecord& UpdatedRecord);

    UFUNCTION(BlueprintPure, Category="Naija City|Garage|Ownership")
    const TArray<FNaijaCityOwnedVehicleRecord>& GetOwnedVehicles() const { return OwnedVehicles; }

protected:
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, SaveGame, Category="Naija City|Garage|Ownership")
    TArray<FNaijaCityOwnedVehicleRecord> OwnedVehicles;

private:
    int32 FindVehicleIndex(FGuid VehicleInstanceId) const;
};
