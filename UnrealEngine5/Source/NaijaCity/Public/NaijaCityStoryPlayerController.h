#pragma once

#include "CoreMinimal.h"
#include "GameFramework/PlayerController.h"
#include "NaijaCityStoryPlayerController.generated.h"

class ACharacter;
class UNaijaCityCharacterProfile;

/**
 * Story Mode controller for switching between the three playable protagonists.
 * Assign Karo, Zee, and Bami character Blueprint classes in the GameMode defaults.
 */
UCLASS()
class NAIJACITY_API ANaijaCityStoryPlayerController : public APlayerController
{
    GENERATED_BODY()

public:
    ANaijaCityStoryPlayerController();

protected:
    virtual void BeginPlay() override;
    virtual void SetupInputComponent() override;

    UPROPERTY(EditDefaultsOnly, Category = "Naija City|Characters")
    TArray<TObjectPtr<UNaijaCityCharacterProfile>> PlayableCharacterProfiles;

    UPROPERTY(EditDefaultsOnly, Category = "Naija City|Characters", meta = (ClampMin = "0.0"))
    float SpawnSpacing = 180.0f;

private:
    UPROPERTY()
    TArray<TObjectPtr<ACharacter>> SpawnedCharacters;

    int32 ActiveCharacterIndex = INDEX_NONE;

    void SwitchToCharacter(int32 RequestedIndex);
    void SwitchToNextCharacter();
    void SwitchToPreviousCharacter();
};
