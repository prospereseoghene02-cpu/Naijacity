#pragma once

#include "CoreMinimal.h"
#include "Engine/PrimaryDataAsset.h"
#include "NaijaCityCharacterProfile.generated.h"

class ACharacter;

UENUM(BlueprintType)
enum class ENaijaCityComplexion : uint8
{
    MediumBrown UMETA(DisplayName = "Medium Brown")
};

/**
 * Authored character identity and spawn data for a Story Mode protagonist.
 * Create one Data Asset each for Karo, Zee, and Bami in the UE editor.
 */
UCLASS(BlueprintType)
class NAIJACITY_API UNaijaCityCharacterProfile : public UPrimaryDataAsset
{
    GENERATED_BODY()

public:
    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Identity")
    FName CharacterId = NAME_None;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Identity")
    FText DisplayName;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Identity", meta = (MultiLine = "true"))
    FText CharacterDescription;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Appearance")
    ENaijaCityComplexion Complexion = ENaijaCityComplexion::MediumBrown;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Gameplay")
    TSubclassOf<ACharacter> CharacterClass;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Gameplay", meta = (ClampMin = "0"))
    int32 SwitchOrder = 0;
};
