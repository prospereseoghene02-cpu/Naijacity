#pragma once

#include "CoreMinimal.h"
#include "Engine/DataAsset.h"
#include "NaijaCityVehicleDefinition.generated.h"

UENUM(BlueprintType)
enum class ENaijaCityVehicleAcquisitionClass : uint8
{
    Standard UMETA(DisplayName="Standard Dealership"),
    Premium UMETA(DisplayName="Premium Dealership"),
    RealMoneyExclusive UMETA(DisplayName="Exclusive Collection")
};

UENUM(BlueprintType)
enum class ENaijaCityVehicleBodyStyle : uint8
{
    SUV,
    Sedan,
    SportsCar,
    GrandTourer,
    Utility
};

/**
 * Authoritative catalogue definition. Acquisition class determines the only
 * permitted purchase route; UI must not infer payment type from price fields.
 */
UCLASS(BlueprintType)
class NAIJACITY_API UNaijaCityVehicleDefinition : public UDataAsset
{
    GENERATED_BODY()

public:
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Vehicle")
    FName VehicleDefinitionId = NAME_None;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Vehicle")
    FText DisplayName;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Vehicle")
    ENaijaCityVehicleAcquisitionClass AcquisitionClass = ENaijaCityVehicleAcquisitionClass::Standard;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Vehicle")
    ENaijaCityVehicleBodyStyle BodyStyle = ENaijaCityVehicleBodyStyle::Sedan;

    /** Used only by Standard and Premium entries. Must be zero for Exclusive entries. */
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Economy", meta=(ClampMin="0"))
    int64 NairaPrice = 0;

    /** Platform store product identifier. Required only for Exclusive entries. */
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Economy")
    FString RealMoneyProductId;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Features")
    bool bHasBulletResistantProtection = false;

    /** Fraction of eligible incoming damage mitigated, from 0 to 0.9. */
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Features", meta=(ClampMin="0.0", ClampMax="0.9"))
    float DamageResistanceFraction = 0.0f;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Features")
    bool bSupportsInteriorAmbientLighting = false;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category="Naija City|Features", meta=(ClampMin="0.0", ClampMax="10.0"))
    float MaxAmbientLightIntensity = 3.0f;

    UFUNCTION(BlueprintPure, Category="Naija City|Vehicle")
    bool IsCatalogueDefinitionValid() const
    {
        if (VehicleDefinitionId.IsNone() || DisplayName.IsEmpty())
        {
            return false;
        }

        if (AcquisitionClass == ENaijaCityVehicleAcquisitionClass::RealMoneyExclusive)
        {
            return NairaPrice == 0
                && !RealMoneyProductId.IsEmpty()
                && (!bHasBulletResistantProtection || DamageResistanceFraction > 0.0f);
        }

        return NairaPrice > 0 && RealMoneyProductId.IsEmpty()
            && !bHasBulletResistantProtection
            && !bSupportsInteriorAmbientLighting;
    }

    UFUNCTION(BlueprintPure, Category="Naija City|Vehicle")
    bool IsRealMoneyExclusive() const
    {
        return AcquisitionClass == ENaijaCityVehicleAcquisitionClass::RealMoneyExclusive;
    }
};
