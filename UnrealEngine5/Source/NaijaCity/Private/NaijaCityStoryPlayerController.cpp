#include "NaijaCityStoryPlayerController.h"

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

    if (!GetWorld() || PlayableCharacterClasses.IsEmpty())
    {
        return;
    }

    const FVector Origin = GetPawn() ? GetPawn()->GetActorLocation() : FVector::ZeroVector;
    const FRotator SpawnRotation = GetPawn() ? GetPawn()->GetActorRotation() : FRotator::ZeroRotator;

    for (int32 Index = 0; Index < PlayableCharacterClasses.Num(); ++Index)
    {
        TSubclassOf<ACharacter> CharacterClass = PlayableCharacterClasses[Index];
        if (!CharacterClass)
        {
            SpawnedCharacters.Add(nullptr);
            continue;
        }

        const FVector SpawnLocation = Origin + FVector(0.0f, Index * SpawnSpacing, 0.0f);
        FActorSpawnParameters SpawnParams;
        SpawnParams.SpawnCollisionHandlingOverride =
            ESpawnActorCollisionHandlingMethod::AdjustIfPossibleButAlwaysSpawn;

        ACharacter* NewCharacter = GetWorld()->SpawnActor<ACharacter>(
            CharacterClass, SpawnLocation, SpawnRotation, SpawnParams);

        SpawnedCharacters.Add(NewCharacter);
    }

    // Keep the default pawn if no configured protagonist could be spawned.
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
        &ANaijaCityStoryStoryPlayerController::SwitchToPreviousCharacter);
}

void ANaijaCityStoryPlayerController::SwitchToCharacter(int32 RequestedIndex)
{
    if (!SpawnedCharacters.IsValidIndex(RequestedIndex) || !SpawnedCharacters[RequestedIndex])
    {
        return;
    }

    ACharacter* TargetCharacter = SpawnedCharacters[RequestedIndex];
    if (!IsValid(TargetCharacter))
    {
        return;
    }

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

    for (int32 Offset = 1; Offset <= SpawnedCharacters.Num(); ++Offset)
    {
        const int32 Candidate = (FMath::Max(ActiveCharacterIndex, INDEX_NONE) + Offset)
            % SpawnedCharacters.Num();
        if (SpawnedCharacters.IsValidIndex(Candidate) && SpawnedCharacters[Candidate])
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

    const int32 StartIndex = ActiveCharacterIndex == INDEX_NONE
        ? 0 : ActiveCharacterIndex;

    for (int32 Offset = 1; Offset <= SpawnedCharacters.Num(); ++Offset)
    {
        const int32 Candidate = (StartIndex - Offset + SpawnedCharacters.Num() * 2)
            % SpawnedCharacters.Num();
        if (SpawnedCharacters.IsValidIndex(Candidate) && SpawnedCharacters[Candidate])
        {
            SwitchToCharacter(Candidate);
            return;
        }
    }
}
