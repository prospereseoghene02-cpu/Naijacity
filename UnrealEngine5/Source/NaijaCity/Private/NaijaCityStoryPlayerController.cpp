#include "NaijaCityStoryPlayerController.h"

#include "NaijaCityCharacterProfile.h"
#include "GameFramework/Character.h"
#include "Engine/World.h"
#include "GameFramework/Pawn.h"

ANaijaCityStoryPlayerController::ANaijaCityStoryPlayerController()
{
    bShowMouseCursor = false;
}

void ANaijaCityStoryPlayerController::BeginPlay()
{
    Super::BeginPlay();

    if (!GetWorld() || PlayableCharacterProfiles.IsEmpty())
    {
        return;
    }

    const FVector Origin = GetPawn() ? GetPawn()->GetActorLocation() : FVector::ZeroVector;
    const FRotator SpawnRotation = GetPawn() ? GetPawn()->GetActorRotation() : FRotator::ZeroRotator;

    for (int32 Index = 0; Index < PlayableCharacterProfiles.Num(); ++Index)
    {
        const UNaijaCityCharacterProfile* Profile = PlayableCharacterProfiles[Index];
        if (!Profile || !Profile->CharacterClass)
        {
            SpawnedCharacters.Add(nullptr);
            continue;
        }

        const FVector SpawnLocation = Origin + FVector(0.0f, Index * SpawnSpacing, 0.0f);
        FActorSpawnParameters SpawnParams;
        SpawnParams.SpawnCollisionHandlingOverride =
            ESpawnActorCollisionHandlingMethod::AdjustIfPossibleButAlwaysSpawn;

        ACharacter* NewCharacter = GetWorld()->SpawnActor<ACharacter>(
            Profile->CharacterClass, SpawnLocation, SpawnRotation, SpawnParams);

        SpawnedCharacters.Add(NewCharacter);
    }

    // Possess the first valid configured protagonist. Configure profiles in
    // Karo, Zee, Bami order in the Story Mode controller defaults.
    for (int32 Index = 0; Index < SpawnedCharacters.Num(); ++Index)
    {
        if (SpawnedCharacters[Index])
        {
            SwitchToCharacter(Index);
            break;
        }
    }
}

void ANaijaCityStoryPlayerController::SetupInputComponent()
{
    Super::SetupInputComponent();

    check(InputComponent);
    InputComponent->BindAction("SwitchCharacterNext", IE_Pressed, this,
        &ANaijaCityStoryPlayerController::SwitchToNextCharacter);
    InputComponent->BindAction("SwitchCharacterPrevious", IE_Pressed, this,
        &ANaijaCityStoryPlayerController::SwitchToPreviousCharacter);
}

void ANaijaCityStoryPlayerController::SwitchToCharacter(int32 RequestedIndex)
{
    if (!SpawnedCharacters.IsValidIndex(RequestedIndex) || !IsValid(SpawnedCharacters[RequestedIndex]))
    {
        return;
    }

    ACharacter* TargetCharacter = SpawnedCharacters[RequestedIndex];
    if (GetPawn() != TargetCharacter)
    {
        Possess(TargetCharacter);
    }

    ActiveCharacterIndex = RequestedIndex;
}

void ANaijaCityStoryPlayerController::SwitchToNextCharacter()
{
    if (SpawnedCharacters.IsEmpty())
    {
        return;
    }

    const int32 StartIndex = ActiveCharacterIndex == INDEX_NONE ? -1 : ActiveCharacterIndex;
    for (int32 Offset = 1; Offset <= SpawnedCharacters.Num(); ++Offset)
    {
        const int32 Candidate = (StartIndex + Offset) % SpawnedCharacters.Num();
        if (SpawnedCharacters.IsValidIndex(Candidate) && IsValid(SpawnedCharacters[Candidate]))
        {
            SwitchToCharacter(Candidate);
            return;
        }
    }
}

void ANaijaCityStoryPlayerController::SwitchToPreviousCharacter()
{
    if (SpawnedCharacters.IsEmpty())
    {
        return;
    }

    const int32 StartIndex = ActiveCharacterIndex == INDEX_NONE ? 0 : ActiveCharacterIndex;
    for (int32 Offset = 1; Offset <= SpawnedCharacters.Num(); ++Offset)
    {
        const int32 Candidate = (StartIndex - Offset + SpawnedCharacters.Num() * 2)
            % SpawnedCharacters.Num();
        if (SpawnedCharacters.IsValidIndex(Candidate) && IsValid(SpawnedCharacters[Candidate]))
        {
            SwitchToCharacter(Candidate);
            return;
        }
    }
}
